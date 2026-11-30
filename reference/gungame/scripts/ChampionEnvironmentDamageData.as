// Readable reference copy - original obfuscated name: ChampionEnvironmentDamageData
package
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   
   public class ChampionEnvironmentDamageData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("ChampionEnvironmentDamageData",ChampionEnvironmentDamageData);
      
      public var championID:Number;
      
      public var damageSourceClass:Class;
      
      public var amount:int;
      
      public function ChampionEnvironmentDamageData()
      {
         super();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeInt(this.championID);
         param1.writeInt(this.amount);
         param1.writeUTF(getQualifiedClassName(this.damageSourceClass));
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.championID = param1.readInt();
         this.amount = param1.readInt();
         this.damageSourceClass = getDefinitionByName(param1.readUTF()) as Class;
      }
   }
}

