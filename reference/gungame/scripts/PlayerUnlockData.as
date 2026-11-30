// Readable reference copy - original obfuscated name: PlayerUnlockData
package
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class PlayerUnlockData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("PlayerUnlockData",PlayerUnlockData);
      
      public var AK47:Boolean = false;
      
      public var Crossbow:Boolean = false;
      
      public var DoomLauncher:Boolean = false;
      
      public var LG:Boolean = false;
      
      public var P1:Boolean = true;
      
      public var P2:Boolean = false;
      
      public var P3:Boolean = false;
      
      public var P4:Boolean = false;
      
      public var P5:Boolean = false;
      
      public var PlasmaRifle:Boolean = false;
      
      public var Railgun:Boolean = false;
      
      public var RocketLauncher1:Boolean = false;
      
      public var RocketLauncher2:Boolean = false;
      
      public var ShockRifle:Boolean = false;
      
      public var Shotgun1:Boolean = false;
      
      public var Shotgun2:Boolean = false;
      
      public var UMP:Boolean = false;
      
      public var GrenadeLauncher:Boolean = false;
      
      public var Flakcannon:Boolean = false;
      
      public var JetpackTutorial:Boolean = true;
      
      public var JetpackStandard:Boolean = false;
      
      public var JetpackFast:Boolean = false;
      
      public var JetpackAtomic:Boolean = false;
      
      public var BasicBoots:Boolean = false;
      
      public var MoonBoots:Boolean = false;
      
      public var KineticBoots:Boolean = false;
      
      public var BloodSucker:Boolean = false;
      
      public var Phaser:Boolean = false;
      
      private var unlockedItemNames:Array = new Array();
      
      public function PlayerUnlockData()
      {
         super();
      }
      
      public function addUnlockedItem(param1:String) : *
      {
         this.unlockedItemNames.push(param1);
      }
      
      public function isUnlocked(param1:String) : Boolean
      {
         var _loc2_:* = 0;
         while(_loc2_ < this.unlockedItemNames.length)
         {
            if(this.unlockedItemNames[_loc2_] == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      public function get tempItemsString() : String
      {
         var _loc1_:String = "";
         var _loc2_:* = 0;
         while(_loc2_ < this.unlockedItemNames.length)
         {
            _loc1_ += String(this.unlockedItemNames[_loc2_] + "%");
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         var _loc2_:Number = this.unlockedItemNames.length;
         param1.writeInt(_loc2_);
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_)
         {
            param1.writeUTF(this.unlockedItemNames[_loc3_]);
            _loc3_++;
         }
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         var _loc2_:Number = param1.readInt();
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_)
         {
            this.addUnlockedItem(param1.readUTF());
            _loc3_++;
         }
      }
   }
}

