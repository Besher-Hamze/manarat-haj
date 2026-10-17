import { Injectable, UnauthorizedException, ConflictException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import * as bcrypt from 'bcrypt';
import { User } from '../../entities/user.entity';
import { Office } from '../../entities/office.entity';
import { RegisterDto, LoginDto, RegisterOfficeDto } from './dto';
import { UserRole, OfficeStatus } from '../../common/enums';

@Injectable()
export class AuthService {
  constructor(
    @InjectRepository(User) private users: Repository<User>,
    @InjectRepository(Office) private offices: Repository<Office>,
    private jwt: JwtService,
  ) {}

  async register(dto: RegisterDto) {
    const exists = await this.users.findOne({ where: { email: dto.email } });
    if (exists) throw new ConflictException('البريد الإلكتروني مستخدم مسبقاً');
    const user = this.users.create({
      ...dto,
      password: await bcrypt.hash(dto.password, 10),
      role: UserRole.USER,
    });
    const saved = await this.users.save(user);
    return this.tokenResponse(saved);
  }

  async registerOffice(dto: RegisterOfficeDto) {
    const exists = await this.users.findOne({ where: { email: dto.email } });
    if (exists) throw new ConflictException('البريد الإلكتروني مستخدم مسبقاً');
    const user = await this.users.save(
      this.users.create({
        email: dto.email,
        password: await bcrypt.hash(dto.password, 10),
        fullName: dto.fullName,
        phone: dto.phone,
        role: UserRole.OFFICE,
      }),
    );
    const office = await this.offices.save(
      this.offices.create({
        name: dto.officeName,
        commercialRegister: dto.commercialRegister,
        licenseNumber: dto.licenseNumber,
        email: dto.email,
        phone: dto.phone,
        city: dto.city,
        address: dto.address,
        description: dto.description,
        status: OfficeStatus.PENDING,
        ownerId: user.id,
      }),
    );
    user.officeId = office.id;
    await this.users.save(user);
    return { ...this.tokenResponse(user), office };
  }

  async login(dto: LoginDto) {
    const user = await this.users
      .createQueryBuilder('u')
      .addSelect('u.password')
      .where('u.email = :email', { email: dto.email })
      .getOne();
    if (!user || !(await bcrypt.compare(dto.password, user.password))) {
      throw new UnauthorizedException('بيانات الدخول غير صحيحة');
    }
    if (dto.fcmToken) {
      user.fcmToken = dto.fcmToken;
      await this.users.save(user);
    }
    return this.tokenResponse(user);
  }

  private tokenResponse(user: User) {
    const { password: _p, ...safe } = user;
    return {
      accessToken: this.jwt.sign({ sub: user.id, role: user.role }),
      user: safe,
    };
  }
}
