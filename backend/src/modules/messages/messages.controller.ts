import { Body, Controller, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { MessagesService } from './messages.service';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { User } from '../../entities/user.entity';

@ApiTags('messages')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('messages')
export class MessagesController {
  constructor(private messages: MessagesService) {}

  @Get('conversations')
  conversations(@CurrentUser() user: User) {
    return this.messages.conversations(user.id);
  }

  @Get()
  inbox(@CurrentUser() user: User) {
    return this.messages.inbox(user.id);
  }

  @Get('thread/:userId')
  thread(@CurrentUser() user: User, @Param('userId') otherId: string) {
    return this.messages.thread(user.id, otherId);
  }

  @Patch('thread/:userId/read')
  markRead(@CurrentUser() user: User, @Param('userId') otherId: string) {
    return this.messages.markRead(user.id, otherId);
  }

  @Post()
  send(
    @CurrentUser() user: User,
    @Body() body: { receiverId: string; content: string; bookingId?: string },
  ) {
    return this.messages.send(user.id, body.receiverId, body.content, body.bookingId);
  }
}
