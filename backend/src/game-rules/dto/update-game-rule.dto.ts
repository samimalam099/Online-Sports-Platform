import { PartialType } from '@nestjs/swagger';
import { CreateGameRuleDto } from './create-game-rule.dto';

export class UpdateGameRuleDto extends PartialType(CreateGameRuleDto) {}
