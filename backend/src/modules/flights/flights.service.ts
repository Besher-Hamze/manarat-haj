import { Injectable, NotFoundException, ForbiddenException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Flight } from '../../entities/flight.entity';
import { UserRole } from '../../common/enums';

@Injectable()
export class FlightsService {
  constructor(@InjectRepository(Flight) private flights: Repository<Flight>) {}

  publicList() {
    return this.flights.find({ order: { departureTime: 'ASC' } });
  }

  mine(officeId: string) {
    return this.flights.find({ where: { officeId }, order: { departureTime: 'ASC' } });
  }

  async findOne(id: string) {
    const flight = await this.flights.findOne({ where: { id }, relations: ['office'] });
    if (!flight) throw new NotFoundException('الرحلة غير موجودة');
    return flight;
  }

  create(officeId: string, data: Partial<Flight>) {
    return this.flights.save(this.flights.create({ ...data, officeId }));
  }

  async update(id: string, officeId: string, data: Partial<Flight>, role: UserRole) {
    const flight = await this.findOne(id);
    if (role !== UserRole.ADMIN && flight.officeId !== officeId) throw new ForbiddenException();
    Object.assign(flight, data);
    return this.flights.save(flight);
  }

  async remove(id: string, officeId: string, role: UserRole) {
    const flight = await this.findOne(id);
    if (role !== UserRole.ADMIN && flight.officeId !== officeId) throw new ForbiddenException();
    await this.flights.remove(flight);
    return { ok: true };
  }
}
