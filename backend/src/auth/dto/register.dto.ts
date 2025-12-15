import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsString, MinLength, IsOptional } from 'class-validator';

export class RegisterDto {
  @ApiProperty({
    description: 'Organization name',
    example: 'Baghdad Trading Co.',
  })
  @IsString()
  organizationName: string;

  @ApiProperty({
    description: 'Business type',
    example: 'retail',
  })
  @IsString()
  businessType: string;

  @ApiProperty({
    description: 'Admin user email',
    example: 'admin@company.iq',
  })
  @IsEmail()
  email: string;

  @ApiProperty({
    description: 'Admin password',
    example: 'SecurePassword123!',
    minLength: 8,
  })
  @IsString()
  @MinLength(8)
  password: string;

  @ApiProperty({
    description: 'First name',
    example: 'Ahmed',
  })
  @IsString()
  firstName: string;

  @ApiProperty({
    description: 'Last name',
    example: 'Al-Mansouri',
  })
  @IsString()
  lastName: string;

  @ApiProperty({
    description: 'Phone number',
    example: '+964 770 123 4567',
    required: false,
  })
  @IsOptional()
  @IsString()
  phoneNumber?: string;
}
