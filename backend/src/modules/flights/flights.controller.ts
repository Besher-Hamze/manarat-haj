import { Body, Controller, Delete, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { FlightsService } from './flights.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '../../common/enums';
import { User } from '../../entities/user.entity';
import { Flight } from '../../entities/flight.entity';

@ApiTags('flights')
@Controller('flights')
export class FlightsController {
  constructor(private flights: FlightsService) {}

  @Get()
  list() {
    return this.flights.publicList();
  }

  @Get('mine')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE)
  mine(@CurrentUser() user: User) {
    return this.flights.mine(user.officeId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.flights.findOne(id);
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE)
  create(@CurrentUser() user: User, @Body() body: Partial<Flight>) {
    return this.flights.create(user.officeId, body);
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE, UserRole.ADMIN)
  update(@Param('id') id: string, @CurrentUser() user: User, @Body() body: Partial<Flight>) {
    return this.flights.update(id, user.officeId, body, user.role);
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE, UserRole.ADMIN)
  remove(@Param('id') id: string, @CurrentUser() user: User) {
    return this.flights.remove(id, user.officeId, user.role);
  }
}
