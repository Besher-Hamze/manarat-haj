import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Hotel } from '../../entities/hotel.entity';
import { UserRole } from '../../common/enums';

@Injectable()
export class HotelsService {
  constructor(@InjectRepository(Hotel) private hotels: Repository<Hotel>) {}

  publicList() {
    return this.hotels.find({ order: { stars: 'DESC' } });
  }

  mine(officeId: string) {
    return this.hotels.find({ where: { officeId }, order: { createdAt: 'DESC' } });
  }

  async findOne(id: string) {
    const hotel = await this.hotels.findOne({ where: { id }, relations: ['office'] });
    if (!hotel) throw new NotFoundException('الفندق غير موجود');
    return hotel;
  }

  create(officeId: string, data: Partial<Hotel>) {
    return this.hotels.save(this.hotels.create({ ...data, officeId }));
  }

  async update(id: string, officeId: string, data: Partial<Hotel>, role: UserRole) {
    const hotel = await this.findOne(id);
    if (role !== UserRole.ADMIN && hotel.officeId !== officeId) throw new ForbiddenException();
    Object.assign(hotel, data);
    return this.hotels.save(hotel);
  }

  async remove(id: string, officeId: string, role: UserRole) {
    const hotel = await this.findOne(id);
    if (role !== UserRole.ADMIN && hotel.officeId !== officeId) throw new ForbiddenException();
    await this.hotels.remove(hotel);
    return { ok: true };
  }
}
