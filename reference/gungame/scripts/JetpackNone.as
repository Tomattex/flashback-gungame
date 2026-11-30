// Readable reference copy - original obfuscated name: §_-Tl§
package
{
   import particles.ParticleJetpackStandard;
   
   public class JetpackNone extends Jetpack
   {
      
      public static var $type:String = "jetpack";
      
      public static var $totalFuel:Number = 0;
      
      public static var $consumptionRate:Number = 1;
      
      public static var $rechargeRate:Number = 0.5;
      
      public static var rechargeDelayStatic:Number = 0;
      
      public static var $thrust:Number = 1.5;
      
      public static var maxSpeed:Number = 8;
      
      public static var particleEffect:Class = ParticleJetpackStandard;
      
      public static var $fullName:String = "No Jetpack";
      
      public static var $group:String = "nulls";
      
      public static var $matchCurrencyCost:Number = 0;
      
      public static var $icon:Class = IconEmptySlot;
      
      public function JetpackNone()
      {
         super();
         totalFuel = $totalFuel;
         consumptionRate = $consumptionRate;
         rechargeRate = $rechargeRate;
         rechargeDelay = rechargeDelayStatic;
         fuelRemaining = totalFuel;
         fuelRemainingInt = Math.floor(fuelRemaining);
         thrust = $thrust;
         maxRiseSpeed = maxSpeed;
         particles = particleEffect;
      }
   }
}

