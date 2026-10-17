import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Package } from '../../entities/package.entity';
import { Hotel } from '../../entities/hotel.entity';
import { Flight } from '../../entities/flight.entity';
import { Office } from '../../entities/office.entity';
import { PackagesService } from './packages.service';
import { PackagesController } from './packages.controller';

@Module({
  imports: [TypeOrmModule.forFeature([Package, Hotel, Flight, Office])],
  providers: [PackagesService],
  controllers: [PackagesController],
  exports: [PackagesService],
})
export class PackagesModule {}
