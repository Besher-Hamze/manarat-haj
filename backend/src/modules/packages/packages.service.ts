import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { In, Repository } from 'typeorm';
import { Package } from '../../entities/package.entity';
import { Hotel } from '../../entities/hotel.entity';
import { Flight } from '../../entities/flight.entity';
import { PackageStatus, UserRole, OfficeStatus } from '../../common/enums';
import { Office } from '../../entities/office.entity';

@Injectable()
export class PackagesService {
  constructor(
    @InjectRepository(Package) private packages: Repository<Package>,
    @InjectRepository(Hotel) private hotels: Repository<Hotel>,
    @InjectRepository(Flight) private flights: Repository<Flight>,
    @InjectRepository(Office) private offices: Repository<Office>,
  ) {}

  async publicList(filters: { type?: string; officeId?: string; minPrice?: number; maxPrice?: number }) {
    const qb = this.packages
      .createQueryBuilder('p')
      .leftJoinAndSelect('p.office', 'office')
      .leftJoinAndSelect('p.category', 'category')
      .leftJoinAndSelect('p.hotels', 'hotels')
      .leftJoinAndSelect('p.flights', 'flights')
      .where('p.status = :status', { status: PackageStatus.PUBLISHED })
      .andWhere('office.status = :officeStatus', { officeStatus: OfficeStatus.APPROVED });
    if (filters.type) qb.andWhere('p.type = :type', { type: filters.type });
    if (filters.officeId) qb.andWhere('p.officeId = :officeId', { officeId: filters.officeId });
    if (filters.minPrice) qb.andWhere('p.price >= :minPrice', { minPrice: filters.minPrice });
    if (filters.maxPrice) qb.andWhere('p.price <= :maxPrice', { maxPrice: filters.maxPrice });
    return qb.orderBy('p.price', 'ASC').getMany();
  }

  async compare(ids: string[]) {
    if (!ids.length) return [];
    return this.packages.find({
      where: { id: In(ids), status: PackageStatus.PUBLISHED },
      relations: ['office', 'hotels', 'flights', 'category'],
    });
  }

  async findOne(id: string) {
    const pkg = await this.packages.findOne({
      where: { id },
      relations: ['office', 'hotels', 'flights', 'category'],
    });
    if (!pkg) throw new NotFoundException('الباقة غير موجودة');
    return pkg;
  }

  mine(officeId: string) {
    return this.packages.find({
      where: { officeId },
      relations: ['hotels', 'flights', 'category'],
      order: { createdAt: 'DESC' },
    });
  }

  async create(officeId: string, data: Partial<Package> & { hotelIds?: string[]; flightIds?: string[] }) {
    const { hotelIds, flightIds, ...rest } = data;
    const pkg = this.packages.create({ ...rest, officeId });
    if (hotelIds?.length) pkg.hotels = await this.hotels.findBy({ id: In(hotelIds) });
    if (flightIds?.length) pkg.flights = await this.flights.findBy({ id: In(flightIds) });
    return this.packages.save(pkg);
  }

  async update(
    id: string,
    officeId: string,
    data: Partial<Package> & { hotelIds?: string[]; flightIds?: string[] },
    role: UserRole,
  ) {
    const pkg = await this.findOne(id);
    if (role !== UserRole.ADMIN && pkg.officeId !== officeId) throw new ForbiddenException();
    const { hotelIds, flightIds, ...rest } = data;
    Object.assign(pkg, rest);
    if (hotelIds) pkg.hotels = await this.hotels.findBy({ id: In(hotelIds) });
    if (flightIds) pkg.flights = await this.flights.findBy({ id: In(flightIds) });
    return this.packages.save(pkg);
  }

  async remove(id: string, officeId: string, role: UserRole) {
    const pkg = await this.findOne(id);
    if (role !== UserRole.ADMIN && pkg.officeId !== officeId) throw new ForbiddenException();
    await this.packages.remove(pkg);
    return { ok: true };
  }
}
