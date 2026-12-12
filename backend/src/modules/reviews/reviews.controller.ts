import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Patch, Put, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { ReviewsService } from './reviews.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { UserRole } from '../../common/enums';
import { User } from '../../entities/user.entity';
import { ReplyReviewDto, UpsertReviewDto } from './dto';

@ApiTags('reviews')
@Controller('reviews')
export class ReviewsController {
  constructor(private reviews: ReviewsService) {}

  /** عام: تقييمات مكتب مع المتوسط والتوزيع. */
  @Get('office/:officeId')
  forOffice(@Param('officeId', ParseUUIDPipe) officeId: string) {
    return this.reviews.forOffice(officeId);
  }

  @Get('office/:officeId/mine')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  myStatus(@Param('officeId', ParseUUIDPipe) officeId: string, @CurrentUser() user: User) {
    return this.reviews.myStatus(user, officeId);
  }

  /** إضافة أو تعديل تقييم المستخدم للمكتب. */
  @Put('office/:officeId')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.USER)
  upsert(
    @Param('officeId', ParseUUIDPipe) officeId: string,
    @Body() body: UpsertReviewDto,
    @CurrentUser() user: User,
  ) {
    return this.reviews.upsert(user, officeId, body);
  }

  @Get('my-office')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE)
  myOffice(@CurrentUser() user: User) {
    return this.reviews.myOffice(user);
  }

  @Get()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.ADMIN)
  all() {
    return this.reviews.all();
  }

  @Patch(':id/reply')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(UserRole.OFFICE, UserRole.ADMIN)
  reply(@Param('id', ParseUUIDPipe) id: string, @Body() body: ReplyReviewDto, @CurrentUser() user: User) {
    return this.reviews.reply(user, id, body);
  }

  @Delete(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  remove(@Param('id', ParseUUIDPipe) id: string, @CurrentUser() user: User) {
    return this.reviews.remove(user, id);
  }
}
