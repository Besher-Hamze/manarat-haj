import { Body, Controller, Delete, Get, Param, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { PackagesService } from './packages.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '../../common/enums';
import { User } from '../../entities/user.entity';
import { Package } from '../../entities/package.entity';

@ApiTags('packages')
@Controller('packages')
export class PackagesController {
  constructor(private packages: PackagesService) {}

  @Get()
  list(
    @Query('type') type?: string,
    @Query('officeId') officeId?: string,
    @Query('minPrice') minPrice?: number,
    @Query('maxPrice') maxPrice?: number,
  ) {
    return this.packages.publicList({ type, officeId, minPrice, maxPrice });
  }

  @Get('compare')
  compare(@Query('ids') ids: string) {
    return this.packages.compare((ids || '').split(',').filter(Boolean));
  }

  @Get('mine')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE)
  mine(@CurrentUser() user: User) {
    return this.packages.mine(user.officeId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.packages.findOne(id);
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE)
  create(@CurrentUser() user: User, @Body() body: Partial<Package> & { hotelIds?: string[]; flightIds?: string[] }) {
    return this.packages.create(user.officeId, body);
  }

  @Patch(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE, UserRole.ADMIN)
  update(
    @Param('id') id: string,
    @CurrentUser() user: User,
    @Body() body: Partial<Package> & { hotelIds?: string[]; flightIds?: string[] },
  ) {
    return this.packages.update(id, user.officeId, body, user.role);
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE, UserRole.ADMIN)
  remove(@Param('id') id: string, @CurrentUser() user: User) {
    return this.packages.remove(id, user.officeId, user.role);
  }
}
