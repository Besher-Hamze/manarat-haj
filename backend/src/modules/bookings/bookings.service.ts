import { Injectable, NotFoundException, ForbiddenException, BadRequestException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Booking } from '../../entities/booking.entity';
import { BookingDocument } from '../../entities/booking-document.entity';
import { Package } from '../../entities/package.entity';
import { User } from '../../entities/user.entity';
import { BookingStatus, NotificationType, UserRole } from '../../common/enums';
import { NotificationsService } from '../notifications/notifications.service';

@Injectable()
export class BookingsService {
  constructor(
    @InjectRepository(Booking) private bookings: Repository<Booking>,
    @InjectRepository(BookingDocument) private docs: Repository<BookingDocument>,
    @InjectRepository(Package) private packages: Repository<Package>,
    private notifications: NotificationsService,
  ) {}

  async create(user: User, data: { packageId: string; pilgrimsCount?: number; notes?: string }) {
    const pkg = await this.packages.findOne({ where: { id: data.packageId } });
    if (!pkg) throw new NotFoundException('الباقة غير موجودة');
    const count = data.pilgrimsCount || 1;
    const booking = await this.bookings.save(
      this.bookings.create({
        userId: user.id,
        packageId: pkg.id,
        officeId: pkg.officeId,
        pilgrimsCount: count,
        totalPrice: Number(pkg.price) * count,
        notes: data.notes,
        travelDate: pkg.startDate,
        returnDate: pkg.endDate,
        status: BookingStatus.PENDING,
      }),
    );
    await this.notifications.createForOfficeStaff(
      pkg.officeId,
      'طلب حجز جديد',
      `طلب حجز من ${user.fullName} لباقة ${pkg.title}`,
      NotificationType.BOOKING,
      { bookingId: booking.id },
    );
    return this.findOne(booking.id);
  }

  mine(user: User) {
    const relations = ['user', 'package', 'package.office', 'office'];
    if (user.role === UserRole.OFFICE) {
      return this.bookings.find({ where: { officeId: user.officeId }, relations, order: { createdAt: 'DESC' } });
    }
    if (user.role === UserRole.ADMIN) {
      return this.bookings.find({ relations, order: { createdAt: 'DESC' } });
    }
    return this.bookings.find({ where: { userId: user.id }, relations, order: { createdAt: 'DESC' } });
  }

  async findOne(id: string) {
    const booking = await this.bookings.findOne({
      where: { id },
      relations: ['user', 'package', 'package.hotels', 'package.flights', 'office', 'documents'],
    });
    if (!booking) throw new NotFoundException('الحجز غير موجود');
    return booking;
  }

  async updateStatus(id: string, user: User, status: BookingStatus, rejectionReason?: string) {
    const booking = await this.findOne(id);
    if (user.role === UserRole.OFFICE && booking.officeId !== user.officeId) {
      throw new ForbiddenException();
    }
    if (user.role === UserRole.USER && booking.userId !== user.id) {
      throw new ForbiddenException();
    }
    if (user.role === UserRole.USER && status !== BookingStatus.CANCELLED) {
      throw new ForbiddenException();
    }
    booking.status = status;
    if (status === BookingStatus.REJECTED) booking.rejectionReason = rejectionReason || '';
    await this.bookings.save(booking);
    await this.notifications.create(
      booking.userId,
      'تحديث حالة الحجز',
      `تم تحديث حالة حجزك إلى: ${status}`,
      NotificationType.BOOKING,
      { bookingId: id, status },
    );
    return this.findOne(id);
  }

  async issueInvoice(id: string, user: User) {
    const booking = await this.findOne(id);
    if (user.role !== UserRole.ADMIN && booking.officeId !== user.officeId) {
      throw new ForbiddenException();
    }
    if (![BookingStatus.ACCEPTED, BookingStatus.CONFIRMED, BookingStatus.INVOICED].includes(booking.status)) {
      throw new BadRequestException('لا يمكن إصدار فاتورة قبل قبول الحجز');
    }
    booking.invoiceNumber = `INV-${Date.now()}`;
    booking.status = BookingStatus.INVOICED;
    booking.invoiceHtml = this.buildInvoice(booking);
    await this.bookings.save(booking);
    await this.docs.save(
      this.docs.create({
        bookingId: booking.id,
        name: `فاتورة ${booking.invoiceNumber}`,
        url: `/api/bookings/${booking.id}/invoice`,
        type: 'INVOICE',
      }),
    );
    await this.notifications.create(
      booking.userId,
      'صدور الفاتورة',
      `تم إصدار فاتورة الحجز رقم ${booking.invoiceNumber}`,
      NotificationType.BOOKING,
      { bookingId: id },
    );
    return this.findOne(id);
  }

  async addDocument(id: string, user: User, name: string, url: string, type = 'GENERAL') {
    const booking = await this.findOne(id);
    if (user.role === UserRole.OFFICE && booking.officeId !== user.officeId) throw new ForbiddenException();
    if (user.role === UserRole.USER && booking.userId !== user.id) throw new ForbiddenException();
    await this.docs.save(this.docs.create({ bookingId: id, name, url, type }));
    return this.findOne(id);
  }

  private buildInvoice(booking: Booking) {
    return `
      <html dir="rtl" lang="ar"><body style="font-family:Tahoma;padding:24px">
      <h1>منارة الحج والعمرة</h1>
      <h2>فاتورة ${booking.invoiceNumber}</h2>
      <p>العميل: ${booking.user?.fullName}</p>
      <p>الباقة: ${booking.package?.title}</p>
      <p>عدد المعتمرين: ${booking.pilgrimsCount}</p>
      <p>الإجمالي: ${booking.totalPrice} ر.س</p>
      <p>تاريخ السفر: ${booking.travelDate} — العودة: ${booking.returnDate}</p>
      </body></html>
    `;
  }
}
