import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { User } from '../../entities/user.entity';
import { Office } from '../../entities/office.entity';
import { Package } from '../../entities/package.entity';
import { Booking } from '../../entities/booking.entity';
import { StatsService } from './stats.service';
import { StatsController } from './stats.controller';

@Module({
  imports: [TypeOrmModule.forFeature([User, Office, Package, Booking])],
  providers: [StatsService],
  controllers: [StatsController],
})
export class StatsModule {}
