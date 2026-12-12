import { Module, forwardRef } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { Office } from '../../entities/office.entity';
import { User } from '../../entities/user.entity';
import { Package } from '../../entities/package.entity';
import { Hotel } from '../../entities/hotel.entity';
import { Flight } from '../../entities/flight.entity';
import { OfficesService } from './offices.service';
import { OfficesController } from './offices.controller';
import { ReviewsModule } from '../reviews/reviews.module';
import { NotificationsModule } from '../notifications/notifications.module';

@Module({
  imports: [TypeOrmModule.forFeature([Office, User, Package, Hotel, Flight]), forwardRef(() => NotificationsModule), ReviewsModule],
  providers: [OfficesService],
  controllers: [OfficesController],
  exports: [OfficesService],
})
export class OfficesModule {}
