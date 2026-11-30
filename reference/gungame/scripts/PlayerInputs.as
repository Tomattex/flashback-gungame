// Readable reference copy - original obfuscated name: PlayerInputs
package
{
   import flash.geom.Point;
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class PlayerInputs implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("PlayerInputs",PlayerInputs);
      
      public var upPressed:Boolean = false;
      
      public var downPressed:Boolean = false;
      
      public var leftPressed:Boolean = false;
      
      public var rightPressed:Boolean = false;
      
      public var firePressed:Boolean = false;
      
      public var reloadPressed:Boolean = false;
      
      public var mousePosition:Point = new Point(0,0);
      
      public var changeWeaponPressed:Boolean = false;
      
      public function PlayerInputs()
      {
         super();
      }
      
      public function clone() : PlayerInputs
      {
         var _loc1_:PlayerInputs = new PlayerInputs();
         _loc1_.upPressed = this.upPressed;
         _loc1_.downPressed = this.downPressed;
         _loc1_.leftPressed = this.leftPressed;
         _loc1_.rightPressed = this.rightPressed;
         _loc1_.firePressed = this.firePressed;
         _loc1_.reloadPressed = this.reloadPressed;
         _loc1_.mousePosition = this.mousePosition;
         return _loc1_;
      }
      
      public function equalsInputs(param1:PlayerInputs) : Boolean
      {
         if(this.upPressed != param1.upPressed || this.downPressed != param1.downPressed || this.leftPressed != param1.leftPressed || this.rightPressed != param1.rightPressed || this.firePressed != param1.firePressed || this.reloadPressed != param1.reloadPressed || this.changeWeaponPressed != param1.changeWeaponPressed)
         {
            return false;
         }
         return true;
      }
      
      public function onlyFireJustPressed(param1:PlayerInputs) : Boolean
      {
         if(this.upPressed == param1.upPressed && this.downPressed == param1.downPressed && this.leftPressed == param1.leftPressed && this.rightPressed == param1.rightPressed && this.reloadPressed == param1.reloadPressed && this.changeWeaponPressed == param1.changeWeaponPressed && this.firePressed == false && param1.firePressed == true)
         {
            return true;
         }
         return false;
      }
      
      public function copyFrom(param1:PlayerInputs) : *
      {
         this.upPressed = param1.upPressed;
         this.downPressed = param1.downPressed;
         this.leftPressed = param1.leftPressed;
         this.rightPressed = param1.rightPressed;
         this.firePressed = param1.firePressed;
         this.reloadPressed = param1.reloadPressed;
         this.mousePosition.x = param1.mousePosition.x;
         this.mousePosition.y = param1.mousePosition.y;
         this.changeWeaponPressed = param1.changeWeaponPressed;
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.upPressed = param1.readBoolean();
         this.downPressed = param1.readBoolean();
         this.leftPressed = param1.readBoolean();
         this.rightPressed = param1.readBoolean();
         this.firePressed = param1.readBoolean();
         this.reloadPressed = param1.readBoolean();
         this.mousePosition = new Point(param1.readInt(),param1.readInt());
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeBoolean(this.upPressed);
         param1.writeBoolean(this.downPressed);
         param1.writeBoolean(this.leftPressed);
         param1.writeBoolean(this.rightPressed);
         param1.writeBoolean(this.firePressed);
         param1.writeBoolean(this.reloadPressed);
         param1.writeInt(this.mousePosition.x);
         param1.writeInt(this.mousePosition.y);
      }
   }
}

