import {
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Office } from '../../entities/office.entity';
import { User } from '../../entities/user.entity';
import { Package } from '../../entities/package.entity';
import { Hotel } from '../../entities/hotel.entity';
import { Flight } from '../../entities/flight.entity';
import { OfficeStatus, PackageStatus, UserRole, NotificationType } from '../../common/enums';
import { NotificationsService } from '../notifications/notifications.service';
import { ReviewsService } from '../reviews/reviews.service';

@Injectable()
export class OfficesService {
  constructor(
    @InjectRepository(Office) private offices: Repository<Office>,
    @InjectRepository(User) private users: Repository<User>,
    @InjectRepository(Package) private packages: Repository<Package>,
    @InjectRepository(Hotel) private hotels: Repository<Hotel>,
    @InjectRepository(Flight) private flights: Repository<Flight>,
    private notifications: NotificationsService,
    private reviews: ReviewsService,
  ) {}

  findAll(status?: OfficeStatus) {
    return this.offices.find({
      where: status ? { status } : {},
      relations: ['owner'],
      order: { createdAt: 'DESC' },
    });
  }

  async findOne(id: string) {
    const office = await this.offices.findOne({
      where: { id },
      relations: ['owner', 'packages', 'hotels', 'flights'],
    });
    if (!office) throw new NotFoundException('المكتب غير موجود');
    return office;
  }

  async findApproved() {
    const offices = await this.offices.find({
      where: { status: OfficeStatus.APPROVED },
      order: { name: 'ASC' },
    });
    if (!offices.length) return [];
    const ids = offices.map((o) => o.id);
    const [pkgRows, placeRows, flightRows, ratings] = await Promise.all([
      this.packages
        .createQueryBuilder('p')
        .select('p.officeId', 'officeId')
        .addSelect('COUNT(*)', 'count')
        .where('p.officeId IN (:...ids)', { ids })
        .andWhere('p.status = :st', { st: PackageStatus.PUBLISHED })
        .groupBy('p.officeId')
        .getRawMany(),
      this.hotels
        .createQueryBuilder('h')
        .select('h.officeId', 'officeId')
        .addSelect('COUNT(*)', 'count')
        .where('h.officeId IN (:...ids)', { ids })
        .groupBy('h.officeId')
        .getRawMany(),
      this.flights
        .createQueryBuilder('f')
        .select('f.officeId', 'officeId')
        .addSelect('COUNT(*)', 'count')
        .where('f.officeId IN (:...ids)', { ids })
        .groupBy('f.officeId')
        .getRawMany(),
      this.reviews.summaries(ids),
    ]);
    const toMap = (rows: { officeId: string; count: string }[]) =>
      new Map(rows.map((r) => [r.officeId, Number(r.count)]));
    const pkgs = toMap(pkgRows);
    const places = toMap(placeRows);
    const flights = toMap(flightRows);
    return offices.map((o) => ({
      id: o.id,
      name: o.name,
      city: o.city,
      address: o.address,
      description: o.description,
      phone: o.phone,
      logoUrl: o.logoUrl,
      ownerId: o.ownerId,
      packagesCount: pkgs.get(o.id) || 0,
      placesCount: places.get(o.id) || 0,
      flightsCount: flights.get(o.id) || 0,
      ratingAverage: ratings.get(o.id)?.average || 0,
      ratingCount: ratings.get(o.id)?.count || 0,
    }));
  }

  async findPublicProfile(id: string) {
    const office = await this.offices.findOne({
      where: { id, status: OfficeStatus.APPROVED },
      relations: ['packages', 'packages.hotels', 'packages.flights', 'hotels', 'flights'],
    });
    if (!office) throw new NotFoundException('المكتب غير موجود أو غير معتمد');
    const published = (office.packages || []).filter((p) => p.status === PackageStatus.PUBLISHED);
    const places = office.hotels || [];
    const rating = await this.reviews.summary(office.id);
    return {
      id: office.id,
      name: office.name,
      city: office.city,
      address: office.address,
      description: office.description,
      phone: office.phone,
      email: office.email,
      logoUrl: office.logoUrl,
      ownerId: office.ownerId,
      packagesCount: published.length,
      placesCount: places.length,
      flightsCount: (office.flights || []).length,
      ratingAverage: rating.average,
      ratingCount: rating.count,
      packages: published,
      hotels: places.filter((p) => (p.kind || 'HOTEL') === 'HOTEL'),
      restaurants: places.filter((p) => p.kind === 'RESTAURANT'),
      places: places.filter((p) => !['HOTEL', 'RESTAURANT'].includes(p.kind || 'HOTEL')),
      allPlaces: places,
      flights: office.flights || [],
    };
  }

  async myOffice(user: User) {
    if (!user.officeId) throw new NotFoundException('لا يوجد مكتب مرتبط بالحساب');
    return this.findOne(user.officeId);
  }

  async update(id: string, data: Partial<Office>, actor: User) {
    const office = await this.findOne(id);
    if (actor.role !== UserRole.ADMIN && actor.officeId !== id) {
      throw new ForbiddenException();
    }
    const allowed: Record<string, unknown> = {
      name: data.name,
      phone: data.phone,
      city: data.city,
      address: data.address,
      description: data.description,
      logoUrl: data.logoUrl,
    };
    if (actor.role === UserRole.ADMIN) {
      allowed.commercialRegister = data.commercialRegister;
      allowed.licenseNumber = data.licenseNumber;
      allowed.email = data.email;
    }
    await this.offices.update(id, allowed as any);
    return this.findOne(id);
  }

  async review(id: string, status: OfficeStatus, reason?: string) {
    const office = await this.findOne(id);
    office.status = status;
    office.rejectionReason = reason || '';
    await this.offices.save(office);
    const title =
      status === OfficeStatus.APPROVED
        ? 'تم اعتماد مكتبك'
        : status === OfficeStatus.REJECTED
          ? 'تم رفض طلب التسجيل'
          : 'تم تحديث حالة المكتب';
    await this.notifications.create(
      office.ownerId,
      title,
      reason || `حالة المكتب: ${status}`,
      NotificationType.OFFICE,
      { officeId: id, status },
    );
    return office;
  }
}
