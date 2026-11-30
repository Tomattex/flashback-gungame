// Readable reference copy - original obfuscated name: §_-aj§
package
{
   import flash.utils.*;
   
   public class PingManager
   {
      
      public static var pingIntervalMs:Number = 5000;
      
      private var pingInterval:*;
      
      private var pingSendTimes:Array;
      
      public function PingManager()
      {
         super();
         this.pingSendTimes = new Array();
      }
      
      public function startPinging() : *
      {
         this.pingInterval = setInterval(this.sendPingRound,pingIntervalMs);
      }
      
      private function sendPingRound() : *
      {
         var _loc1_:Array = new Array();
         var _loc2_:* = 0;
         while(_loc2_ < GameSession.players.length)
         {
            if(GameSession.players[_loc2_])
            {
               _loc1_[_loc2_] = GameSession.players[_loc2_].ping;
            }
            _loc2_++;
         }
         this.pingSendTimes.push(getTimer());
         GameSession.networkEngine.sendStream.send("recvPing",_loc1_,this.pingSendTimes.length - 1);
      }
      
      public function recvPing(param1:Array, param2:Number) : *
      {
         var _loc3_:* = 0;
         while(_loc3_ < param1.length)
         {
            if(param1[_loc3_])
            {
               GameSession.players[_loc3_].ping = param1[_loc3_];
            }
            _loc3_++;
         }
         GameSession.networkEngine.sendStream.send("recvPong",param2,GameSession.localPlayerIndex);
      }
      
      public function recvPong(param1:Number, param2:Number) : *
      {
         var _loc3_:Number = getTimer() - this.pingSendTimes[param1];
         GameSession.players[param2].ping = _loc3_;
      }
      
      public function destroy() : *
      {
         clearInterval(this.pingInterval);
         this.pingSendTimes = null;
      }
   }
}

