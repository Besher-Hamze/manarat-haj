import { Body, Controller, Delete, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { HotelsService } from './hotels.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '../../common/enums';
import { User } from '../../entities/user.entity';
import { Hotel } from '../../entities/hotel.entity';

@ApiTags('hotels')
@Controller('hotels')
export class HotelsController {
  constructor(private hotels: HotelsService) {}

  @Get()
  list() {
    return this.hotels.publicList();
  }

  @Get('mine')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE)
  mine(@CurrentUser() user: User) {
    return this.hotels.mine(user.officeId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.hotels.findOne(id);
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE)
  create(@CurrentUser() user: User, @Body() body: Partial<Hotel>) {
    return this.hotels.create(user.officeId, body);
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE, UserRole.ADMIN)
  update(@Param('id') id: string, @CurrentUser() user: User, @Body() body: Partial<Hotel>) {
    return this.hotels.update(id, user.officeId, body, user.role);
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE, UserRole.ADMIN)
  remove(@Param('id') id: string, @CurrentUser() user: User) {
    return this.hotels.remove(id, user.officeId, user.role);
  }
}
