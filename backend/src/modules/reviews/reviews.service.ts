import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { Review } from '../../entities/review.entity';
import { Office } from '../../entities/office.entity';
import { Booking } from '../../entities/booking.entity';
import { User } from '../../entities/user.entity';
import { BookingStatus, NotificationType, OfficeStatus, UserRole } from '../../common/enums';
import { NotificationsService } from '../notifications/notifications.service';
import { ReplyReviewDto, UpsertReviewDto } from './dto';

/** حالات الحجز التي تسمح للحاج بتقييم المكتب (تعامل فعلي مع المكتب). */
const REVIEWABLE_STATUSES = [
  BookingStatus.ACCEPTED,
  BookingStatus.CONFIRMED,
  BookingStatus.INVOICED,
  BookingStatus.COMPLETED,
];

export interface RatingSummary {
  average: number;
  count: number;
}

@Injectable()
export class ReviewsService {
  constructor(
    @InjectRepository(Review) private reviews: Repository<Review>,
    @InjectRepository(Office) private offices: Repository<Office>,
    @InjectRepository(Booking) private bookings: Repository<Booking>,
    private notifications: NotificationsService,
  ) {}

  /** متوسط وعدد التقييمات لعدة مكاتب دفعة واحدة. */
  async summaries(officeIds: string[]): Promise<Map<string, RatingSummary>> {
    const map = new Map<string, RatingSummary>();
    if (!officeIds.length) return map;
    const rows = await this.reviews
      .createQueryBuilder('r')
      .select('r.officeId', 'officeId')
      .addSelect('AVG(r.rating)', 'avg')
      .addSelect('COUNT(*)', 'count')
      .where('r.officeId IN (:...officeIds)', { officeIds })
      .groupBy('r.officeId')
      .getRawMany<{ officeId: string; avg: string; count: string }>();
    for (const r of rows) {
      map.set(r.officeId, { average: Math.round(Number(r.avg) * 10) / 10, count: Number(r.count) });
    }
    return map;
  }

  async summary(officeId: string): Promise<RatingSummary> {
    return (await this.summaries([officeId])).get(officeId) || { average: 0, count: 0 };
  }

  /** قائمة تقييمات مكتب مع الملخص وتوزيع النجوم. */
  async forOffice(officeId: string) {
    const items = await this.reviews.find({
      where: { officeId },
      relations: ['user'],
      order: { createdAt: 'DESC' },
    });
    const distribution: Record<number, number> = { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 };
    let sum = 0;
    for (const r of items) {
      distribution[r.rating] = (distribution[r.rating] || 0) + 1;
      sum += r.rating;
    }
    return {
      average: items.length ? Math.round((sum / items.length) * 10) / 10 : 0,
      count: items.length,
      distribution,
      items: items.map((r) => this.toPublic(r)),
    };
  }

  private toPublic(r: Review) {
    return {
      id: r.id,
      officeId: r.officeId,
      userId: r.userId,
      userName: r.user?.fullName || 'حاج',
      rating: r.rating,
      comment: r.comment || '',
      reply: r.reply || '',
      repliedAt: r.repliedAt,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
    };
  }

  private async hasEligibleBooking(userId: string, officeId: string) {
    const n = await this.bookings.count({
      where: { userId, officeId, status: In(REVIEWABLE_STATUSES) },
    });
    return n > 0;
  }

  /** حالة المستخدم الحالي مع مكتب: هل يحق له التقييم، وتقييمه السابق إن وُجد. */
  async myStatus(user: User, officeId: string) {
    const existing = await this.reviews.findOne({
      where: { officeId, userId: user.id },
      relations: ['user'],
    });
    const canReview = user.role === UserRole.USER && (await this.hasEligibleBooking(user.id, officeId));
    return { canReview, review: existing ? this.toPublic(existing) : null };
  }

  async upsert(user: User, officeId: string, dto: UpsertReviewDto) {
    if (user.role !== UserRole.USER) throw new ForbiddenException('التقييم متاح للحجاج فقط');
    const office = await this.offices.findOne({ where: { id: officeId } });
    if (!office || office.status !== OfficeStatus.APPROVED) {
      throw new NotFoundException('المكتب غير موجود أو غير معتمد');
    }
    if (!(await this.hasEligibleBooking(user.id, officeId))) {
      throw new BadRequestException('يمكنك تقييم المكتب بعد قبول حجزك لديه');
    }
    const comment = dto.comment?.trim() || null;
    let review = await this.reviews.findOne({ where: { officeId, userId: user.id } });
    const isNew = !review;
    if (review) {
      review.rating = dto.rating;
      review.comment = comment as string;
    } else {
      review = this.reviews.create({ officeId, userId: user.id, rating: dto.rating, comment: comment as string });
    }
    review = await this.reviews.save(review);
    await this.notifications.createForOfficeStaff(
      officeId,
      isNew ? 'تقييم جديد لمكتبك' : 'تم تعديل تقييم لمكتبك',
      `${user.fullName}: ${'★'.repeat(dto.rating)}${comment ? ` — ${comment.slice(0, 80)}` : ''}`,
      NotificationType.OFFICE,
      { officeId, reviewId: review.id },
    );
    const saved = await this.reviews.findOne({ where: { id: review.id }, relations: ['user'] });
    return this.toPublic(saved!);
  }

  async reply(user: User, id: string, dto: ReplyReviewDto) {
    const review = await this.reviews.findOne({ where: { id }, relations: ['user'] });
    if (!review) throw new NotFoundException('التقييم غير موجود');
    if (user.role !== UserRole.ADMIN && user.officeId !== review.officeId) {
      throw new ForbiddenException();
    }
    const text = dto.reply.trim();
    review.reply = text || (null as unknown as string);
    review.repliedAt = text ? new Date() : (null as unknown as Date);
    await this.reviews.save(review);
    if (text) {
      await this.notifications.create(
        review.userId,
        'ردّ المكتب على تقييمك',
        text.slice(0, 120),
        NotificationType.OFFICE,
        { officeId: review.officeId, reviewId: review.id },
      );
    }
    return this.toPublic(review);
  }

  async remove(user: User, id: string) {
    const review = await this.reviews.findOne({ where: { id } });
    if (!review) throw new NotFoundException('التقييم غير موجود');
    if (user.role !== UserRole.ADMIN && review.userId !== user.id) {
      throw new ForbiddenException();
    }
    await this.reviews.delete(id);
    return { ok: true };
  }

  async myOffice(user: User) {
    if (!user.officeId) throw new NotFoundException('لا يوجد مكتب مرتبط بالحساب');
    return this.forOffice(user.officeId);
  }

  /** للمدير: كل التقييمات مع اسم المكتب. */
  async all() {
    const items = await this.reviews.find({
      relations: ['user', 'office'],
      order: { createdAt: 'DESC' },
      take: 500,
    });
    return items.map((r) => ({ ...this.toPublic(r), officeName: r.office?.name || '' }));
  }
}
