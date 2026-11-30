// Readable reference copy - original obfuscated name: §_-hn§.§_-me§
package network
{
   import levels.LevelDataRaw;
   import flash.events.Event;
   
   public class CreateGameEvent extends Event
   {
      
      public static const CREATE_GAME:String = "createGame";
      
      public var roomName:String;
      
      public var password:String;
      
      public var maxPlayers:Number;
      
      public var levelName:String;
      
      public var levelDataRaw:LevelDataRaw;
      
      public function CreateGameEvent(param1:String, param2:String, param3:String, param4:Number, param5:String, param6:LevelDataRaw = null, param7:Boolean = false, param8:Boolean = false)
      {
         super(param1,param7,param8);
         this.roomName = param2;
         this.password = param3;
         this.maxPlayers = param4;
         this.levelName = param5;
         this.levelDataRaw = param6;
      }
      
      override public function clone() : Event
      {
         return new CreateGameEvent(type,this.roomName,this.password,this.maxPlayers,this.levelName,this.levelDataRaw,bubbles,cancelable);
      }
   }
}

