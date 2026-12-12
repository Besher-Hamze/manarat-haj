import { Module } from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AuthModule } from './modules/auth/auth.module';
import { UsersModule } from './modules/users/users.module';
import { OfficesModule } from './modules/offices/offices.module';
import { PackagesModule } from './modules/packages/packages.module';
import { HotelsModule } from './modules/hotels/hotels.module';
import { FlightsModule } from './modules/flights/flights.module';
import { BookingsModule } from './modules/bookings/bookings.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { CategoriesModule } from './modules/categories/categories.module';
import { ContentModule } from './modules/content/content.module';
import { ChatModule } from './modules/chat/chat.module';
import { MessagesModule } from './modules/messages/messages.module';
import { StatsModule } from './modules/stats/stats.module';
import { SeedModule } from './database/seed.module';
import { ReviewsModule } from './modules/reviews/reviews.module';
import { UploadsModule } from './modules/uploads/uploads.module';
import { HealthController } from './modules/health.controller';
import * as entities from './entities';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (config: ConfigService) => ({
        type: 'postgres',
        host: config.get('DATABASE_HOST', 'localhost'),
        port: Number(config.get('DATABASE_PORT', 5432)),
        username: config.get('DATABASE_USER', 'manarat'),
        password: config.get('DATABASE_PASSWORD', 'manarat_secret'),
        database: config.get('DATABASE_NAME', 'manarat'),
        entities: Object.values(entities),
        synchronize: true,
      }),
    }),
    AuthModule,
    UsersModule,
    OfficesModule,
    PackagesModule,
    HotelsModule,
    FlightsModule,
    BookingsModule,
    NotificationsModule,
    CategoriesModule,
    ContentModule,
    ChatModule,
    MessagesModule,
    StatsModule,
    SeedModule,
    UploadsModule,
    ReviewsModule,
  ],
  controllers: [HealthController],
})
export class AppModule {}
