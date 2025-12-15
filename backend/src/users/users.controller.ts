import { Controller, Get, Param, UseGuards, Req } from '@nestjs/common';
import { ApiTags, ApiBearerAuth } from '@nestjs/swagger';
import { UsersService } from './users.service';

@ApiTags('users')
@ApiBearerAuth()
@Controller('users')
@UseGuards()
export class UsersController {
  constructor(private usersService: UsersService) {}

  @Get()
  async getUsers(@Req() req) {
    return this.usersService.getUsers(req.user);
  }

  @Get(':id')
  async getUser(@Req() req, @Param('id') id: string) {
    return this.usersService.getUser(req.user, id);
  }
}
