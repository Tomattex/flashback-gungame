// Readable reference copy - original obfuscated name: §_-AE§
package
{
   public class AreaHitEffectDefinition
   {
      
      public static var RELATION_ABSOLUTE:String = "relationAbsolute";
      
      public static var RELATION_RELATIVE:String = "relationRelative";
      
      public var effectName:String;
      
      public var effectAmount:Number;
      
      public var effectRelation:String;
      
      public var effectLength:Number;
      
      public var effectRadius:Number;
      
      public var effectRadiusScale:Boolean;
      
      public function AreaHitEffectDefinition(param1:String, param2:String, param3:Number, param4:Number, param5:Number, param6:Boolean)
      {
         super();
         this.effectName = param1;
         this.effectAmount = param3;
         this.effectRelation = param2;
         this.effectLength = param4;
         this.effectRadius = param5;
         this.effectRadiusScale = param6;
      }
   }
}

