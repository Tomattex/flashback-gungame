// Readable reference copy - original obfuscated name: ChampionActionData
package
{
   import gameutils.NetDataCodec;
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class ChampionActionData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("ChampionActionData",ChampionActionData);
      
      public var upPressed:Boolean;
      
      public var downPressed:Boolean;
      
      public var leftPressed:Boolean;
      
      public var rightPressed:Boolean;
      
      public var reloadTriggered:Boolean;
      
      public var weaponSwapped:Boolean;
      
      public var newWeaponSlot:Number;
      
      public var aimMouseX:int;
      
      public var aimMouseY:int;
      
      public var fireStart:Boolean;
      
      public var aimAngle:Number;
      
      public var shotFireID:Number;
      
      public var fireReleased:Boolean;
      
      public var championX:Number;
      
      public var championY:Number;
      
      public var championXVelocity:Number;
      
      public var championYVelocity:Number;
      
      public var championTimeSinceLastJump:Number;
      
      public var crouching:Boolean;
      
      public function ChampionActionData()
      {
         super();
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         var _loc2_:Array = NetDataCodec.intToBoolArray(param1.readShort());
         var _loc3_:Number = 0;
         this.upPressed = _loc2_[_loc3_++];
         this.downPressed = _loc2_[_loc3_++];
         this.leftPressed = _loc2_[_loc3_++];
         this.rightPressed = _loc2_[_loc3_++];
         this.reloadTriggered = _loc2_[_loc3_++];
         this.weaponSwapped = _loc2_[_loc3_++];
         if(this.weaponSwapped)
         {
            this.newWeaponSlot = Number(param1.readBoolean());
         }
         var _loc4_:Boolean = Boolean(_loc2_[_loc3_++]);
         if(_loc4_)
         {
            this.aimMouseX = param1.readInt();
            this.aimMouseY = param1.readInt();
         }
         else
         {
            this.aimMouseX = param1.readShort();
            this.aimMouseY = param1.readShort();
         }
         this.fireStart = _loc2_[_loc3_++];
         if(this.fireStart)
         {
            this.aimAngle = param1.readFloat();
            this.shotFireID = param1.readShort();
         }
         this.fireReleased = _loc2_[_loc3_++];
         this.championX = param1.readFloat();
         this.championY = param1.readFloat();
         this.championXVelocity = param1.readFloat();
         this.championYVelocity = param1.readFloat();
         this.championTimeSinceLastJump = param1.readInt();
         this.crouching = param1.readBoolean();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         var _loc2_:Boolean = false;
         if(this.aimMouseX < 0 || this.aimMouseY < 0 || this.aimMouseX > 65535 || this.aimMouseY > 65535)
         {
            _loc2_ = true;
         }
         var _loc3_:int = NetDataCodec.boolArrayToInt([this.upPressed,this.downPressed,this.leftPressed,this.rightPressed,this.reloadTriggered,this.weaponSwapped,_loc2_,this.fireStart,this.fireReleased]);
         param1.writeShort(_loc3_);
         if(this.weaponSwapped)
         {
            param1.writeBoolean(Boolean(this.newWeaponSlot));
         }
         if(_loc2_)
         {
            param1.writeInt(this.aimMouseX);
            param1.writeInt(this.aimMouseY);
         }
         else
         {
            param1.writeShort(this.aimMouseX);
            param1.writeShort(this.aimMouseY);
         }
         if(this.fireStart)
         {
            param1.writeFloat(this.aimAngle);
            param1.writeShort(this.shotFireID);
         }
         param1.writeFloat(this.championX);
         param1.writeFloat(this.championY);
         param1.writeFloat(this.championXVelocity);
         param1.writeFloat(this.championYVelocity);
         param1.writeInt(this.championTimeSinceLastJump);
         param1.writeBoolean(this.crouching);
      }
   }
}

