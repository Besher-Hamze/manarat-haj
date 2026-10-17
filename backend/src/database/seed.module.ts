import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SeedService } from './seed.service';
import { User, Office, Category, Hotel, Flight, Package, Content, Booking } from '../entities';

@Module({
  imports: [TypeOrmModule.forFeature([User, Office, Category, Hotel, Flight, Package, Content, Booking])],
  providers: [SeedService],
})
export class SeedModule {}
