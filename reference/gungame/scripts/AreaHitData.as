// Readable reference copy - original obfuscated name: AreaHitData
package
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   
   public class AreaHitData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("AreaHitData",AreaHitData);
      
      public var championHitList:Array;
      
      public var shooterID:Number;
      
      public var shooterWeaponType:Class;
      
      public var shooterTeam:Number;
      
      public function AreaHitData()
      {
         super();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeInt(this.championHitList.length);
         var _loc2_:* = 0;
         while(_loc2_ < this.championHitList.length)
         {
            param1.writeObject(this.championHitList[_loc2_]);
            _loc2_++;
         }
         param1.writeInt(this.shooterID);
         param1.writeUTF(getQualifiedClassName(this.shooterWeaponType));
         param1.writeShort(this.shooterTeam);
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.championHitList = new Array();
         var _loc2_:int = param1.readInt();
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_)
         {
            this.championHitList.push(param1.readObject());
            _loc3_++;
         }
         this.shooterID = param1.readInt();
         this.shooterWeaponType = getDefinitionByName(param1.readUTF()) as Class;
         this.shooterTeam = param1.readShort();
      }
   }
}

