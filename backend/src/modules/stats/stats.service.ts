import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from '../../entities/user.entity';
import { Office } from '../../entities/office.entity';
import { Package } from '../../entities/package.entity';
import { Booking } from '../../entities/booking.entity';
import { BookingStatus, OfficeStatus, UserRole } from '../../common/enums';

@Injectable()
export class StatsService {
  constructor(
    @InjectRepository(User) private users: Repository<User>,
    @InjectRepository(Office) private offices: Repository<Office>,
    @InjectRepository(Package) private packages: Repository<Package>,
    @InjectRepository(Booking) private bookings: Repository<Booking>,
  ) {}

  async dashboard() {
    const [users, offices, packages, bookings] = await Promise.all([
      this.users.count(),
      this.offices.count(),
      this.packages.count(),
      this.bookings.count(),
    ]);
    const pendingOffices = await this.offices.count({ where: { status: OfficeStatus.PENDING } });
    const approvedOffices = await this.offices.count({ where: { status: OfficeStatus.APPROVED } });
    const pilgrims = await this.users.count({ where: { role: UserRole.USER } });
    const pendingBookings = await this.bookings.count({ where: { status: BookingStatus.PENDING } });
    const revenueRaw = await this.bookings
      .createQueryBuilder('b')
      .select('COALESCE(SUM(b.totalPrice),0)', 'sum')
      .where('b.status IN (:...st)', {
        st: [BookingStatus.ACCEPTED, BookingStatus.CONFIRMED, BookingStatus.INVOICED, BookingStatus.COMPLETED],
      })
      .getRawOne();

    const bookingsByStatus = await this.bookings
      .createQueryBuilder('b')
      .select('b.status', 'status')
      .addSelect('COUNT(*)', 'count')
      .groupBy('b.status')
      .getRawMany();

    const recentBookings = await this.bookings.find({
      order: { createdAt: 'DESC' },
      take: 8,
    });

    return {
      users,
      pilgrims,
      offices,
      pendingOffices,
      approvedOffices,
      packages,
      bookings,
      pendingBookings,
      revenue: Number(revenueRaw?.sum || 0),
      bookingsByStatus,
      recentBookings,
      health: {
        api: 'ok',
        database: 'ok',
        time: new Date().toISOString(),
      },
    };
  }
}
