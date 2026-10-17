import { Body, Controller, Get, Param, Patch, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { OfficesService } from './offices.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { OfficeStatus, UserRole } from '../../common/enums';
import { User } from '../../entities/user.entity';
import { Office } from '../../entities/office.entity';

@ApiTags('offices')
@Controller('offices')
export class OfficesController {
  constructor(private offices: OfficesService) {}

  @Get('public')
  publicList() {
    return this.offices.findApproved();
  }

  @Get('public/:id')
  publicOne(@Param('id') id: string) {
    return this.offices.findPublicProfile(id);
  }

  @Get()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.ADMIN)
  findAll(@Query('status') status?: OfficeStatus) {
    return this.offices.findAll(status);
  }

  @Get('me')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE)
  mine(@CurrentUser() user: User) {
    return this.offices.myOffice(user);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.offices.findOne(id);
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  update(@Param('id') id: string, @Body() body: Partial<Office>, @CurrentUser() user: User) {
    return this.offices.update(id, body, user);
  }

  @Patch(':id/review')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.ADMIN)
  review(
    @Param('id') id: string,
    @Body('status') status: OfficeStatus,
    @Body('reason') reason?: string,
  ) {
    return this.offices.review(id, status, reason);
  }
}
