// Readable reference copy - original obfuscated name: §_-V2§.GameControllerMatchData
package gamemodes
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   
   public class GameControllerMatchData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("GameControllerMatchData",GameControllerMatchData);
      
      public var scores:Array;
      
      public var scoreLimit:Number;
      
      public var timeRemaining:Number;
      
      public var matchLength:Number;
      
      public var controllerClass:Class;
      
      public var active:Boolean;
      
      public var countdownStarted:Boolean;
      
      public var complete:Boolean;
      
      public var resetItemsEachRound:Boolean;
      
      public var startingMatchCurrency:Number;
      
      public function GameControllerMatchData()
      {
         super();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeInt(this.scoreLimit);
         param1.writeInt(this.timeRemaining);
         param1.writeInt(this.scores.length);
         var _loc2_:* = 0;
         while(_loc2_ < this.scores.length)
         {
            if(this.scores[_loc2_] >= 0)
            {
               param1.writeInt(this.scores[_loc2_]);
            }
            else
            {
               param1.writeInt(-1);
            }
            _loc2_++;
         }
         param1.writeUTF(getQualifiedClassName(this.controllerClass));
         param1.writeBoolean(this.active);
         param1.writeBoolean(this.countdownStarted);
         param1.writeBoolean(this.complete);
         param1.writeInt(this.matchLength);
         param1.writeBoolean(this.resetItemsEachRound);
         param1.writeInt(this.startingMatchCurrency);
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         var _loc4_:Number = NaN;
         this.scoreLimit = param1.readInt();
         this.timeRemaining = param1.readInt();
         this.scores = new Array();
         var _loc2_:int = param1.readInt();
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1.readInt();
            if(_loc4_ >= 0)
            {
               this.scores[_loc3_] = _loc4_;
            }
            _loc3_++;
         }
         this.controllerClass = getDefinitionByName(param1.readUTF()) as Class;
         this.active = param1.readBoolean();
         this.countdownStarted = param1.readBoolean();
         this.complete = param1.readBoolean();
         this.matchLength = param1.readInt();
         this.resetItemsEachRound = param1.readBoolean();
         this.startingMatchCurrency = param1.readInt();
      }
   }
}

