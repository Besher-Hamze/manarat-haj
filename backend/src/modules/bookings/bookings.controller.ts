import { Body, Controller, Get, Header, Param, Patch, Post, Res, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Response } from 'express';
import { BookingsService } from './bookings.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { BookingStatus, UserRole } from '../../common/enums';
import { User } from '../../entities/user.entity';

@ApiTags('bookings')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('bookings')
export class BookingsController {
  constructor(private bookings: BookingsService) {}

  @Get()
  mine(@CurrentUser() user: User) {
    return this.bookings.mine(user);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.bookings.findOne(id);
  }

  @Get(':id/invoice')
  @Header('Content-Type', 'text/html; charset=utf-8')
  async invoice(@Param('id') id: string, @Res() res: Response) {
    const booking = await this.bookings.findOne(id);
    res.send(booking.invoiceHtml || '<p>لا توجد فاتورة بعد</p>');
  }

  @Post()
  create(
    @CurrentUser() user: User,
    @Body() body: { packageId: string; pilgrimsCount?: number; notes?: string },
  ) {
    return this.bookings.create(user, body);
  }

  @Patch(':id/status')
  updateStatus(
    @Param('id') id: string,
    @CurrentUser() user: User,
    @Body('status') status: BookingStatus,
    @Body('rejectionReason') rejectionReason?: string,
  ) {
    return this.bookings.updateStatus(id, user, status, rejectionReason);
  }

  @Post(':id/invoice')
  @UseGuards(RolesGuard)
  @Roles(UserRole.OFFICE, UserRole.ADMIN)
  issueInvoice(@Param('id') id: string, @CurrentUser() user: User) {
    return this.bookings.issueInvoice(id, user);
  }

  @Post(':id/documents')
  addDocument(
    @Param('id') id: string,
    @CurrentUser() user: User,
    @Body() body: { name: string; url: string; type?: string },
  ) {
    return this.bookings.addDocument(id, user, body.name, body.url, body.type);
  }
}
