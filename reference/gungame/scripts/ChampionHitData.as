// Readable reference copy - original obfuscated name: ChampionHitData
package
{
   import gameutils.NetDataCodec;
   import flash.geom.Point;
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class ChampionHitData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("ChampionHitData",ChampionHitData);
      
      public var projectileID:Number;
      
      public var projectileType:Class;
      
      public var shooterID:Number;
      
      public var shooterWeaponType:Class;
      
      public var championHitID:Number;
      
      public var beam:Boolean;
      
      public var vector:Point;
      
      public var position:Point;
      
      public var shooterTeam:Number;
      
      public function ChampionHitData()
      {
         super();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeShort(this.projectileID);
         param1.writeShort(NetDataCodec.projectileToProjectileCode(this.projectileType));
         param1.writeShort(this.shooterID);
         param1.writeShort(NetDataCodec.weaponToWeaponCode(this.shooterWeaponType));
         param1.writeShort(this.championHitID);
         param1.writeBoolean(this.beam);
         param1.writeFloat(this.vector.x);
         param1.writeFloat(this.vector.y);
         param1.writeInt(int(this.position.x));
         param1.writeInt(int(this.position.y));
         param1.writeShort(int(this.shooterTeam));
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.projectileID = param1.readShort();
         this.projectileType = NetDataCodec.projectileCodeToProjectile(param1.readShort());
         this.shooterID = param1.readShort();
         this.shooterWeaponType = NetDataCodec.weaponCodeToWeapon(param1.readShort());
         this.championHitID = param1.readShort();
         this.beam = param1.readBoolean();
         this.vector = new Point(param1.readFloat(),param1.readFloat());
         this.position = new Point(param1.readInt(),param1.readInt());
         this.shooterTeam = param1.readShort();
      }
   }
}

