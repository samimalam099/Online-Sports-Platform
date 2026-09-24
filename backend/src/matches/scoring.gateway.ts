import {
  WebSocketGateway,
  WebSocketServer,
  SubscribeMessage,
  MessageBody,
  ConnectedSocket,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';
import { Logger } from '@nestjs/common';

@WebSocketGateway({
  cors: {
    origin: '*',
  },
})
export class ScoringGateway {
  @WebSocketServer()
  server: Server;

  private readonly logger = new Logger(ScoringGateway.name);

  @SubscribeMessage('joinMatch')
  handleJoinMatch(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { matchId: string },
  ) {
    if (data?.matchId) {
      client.join(`match_${data.matchId}`);
      this.logger.log(`Client ${client.id} joined room match_${data.matchId}`);
    }
  }

  @SubscribeMessage('leaveMatch')
  handleLeaveMatch(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { matchId: string },
  ) {
    if (data?.matchId) {
      client.leave(`match_${data.matchId}`);
      this.logger.log(`Client ${client.id} left room match_${data.matchId}`);
    }
  }

  broadcastMatchScoreUpdated(matchId: string, payload: any) {
    if (this.server) {
      this.server.to(`match_${matchId}`).emit('matchScoreUpdated', payload);
      this.server.emit('matchScoreUpdated', payload); // Broadcast globally as fallback
      this.logger.log(`Broadcasted matchScoreUpdated for match ${matchId}`);
    }
  }
}
