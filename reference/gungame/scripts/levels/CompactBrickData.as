// Readable reference copy - original obfuscated name: §_-Xl§.CompactBrickData
package levels
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class CompactBrickData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("CompactBrickData",CompactBrickData);
      
      public var x:int;
      
      public var y:int;
      
      public var t:int;
      
      public var health:int;
      
      public function CompactBrickData(param1:int = 0, param2:int = 0, param3:int = 0, param4:int = 100)
      {
         super();
         this.x = param1;
         this.y = param2;
         this.t = param3;
         this.health = param4;
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.x = param1.readInt();
         this.y = param1.readInt();
         this.t = param1.readInt();
         this.health = param1.readByte();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeInt(this.x);
         param1.writeInt(this.y);
         param1.writeInt(this.t);
         param1.writeByte(this.health);
      }
   }
}

