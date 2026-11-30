// Readable reference copy - original obfuscated name: ChampionHitEffectDefinition
package
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class ChampionHitEffectDefinition implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("ChampionHitEffectDefinition",ChampionHitEffectDefinition);
      
      public static var RELATION_ABSOLUTE:String = "relationAbsolute";
      
      public static var RELATION_RELATIVE:String = "relationRelative";
      
      public var effectName:String;
      
      public var effectAmount:Number;
      
      public var effectRelation:String;
      
      public var effectLength:Number;
      
      public function ChampionHitEffectDefinition(param1:String = null, param2:String = null, param3:Number = 0, param4:Number = 0)
      {
         super();
         this.effectName = param1;
         this.effectAmount = param3;
         this.effectRelation = param2;
         this.effectLength = param4;
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeUTF(this.effectName);
         param1.writeUTF(this.effectRelation);
         param1.writeInt(this.effectAmount);
         param1.writeInt(this.effectLength);
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.effectName = param1.readUTF();
         this.effectRelation = param1.readUTF();
         this.effectAmount = param1.readInt();
         this.effectLength = param1.readInt();
      }
   }
}

