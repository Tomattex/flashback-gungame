// Readable reference copy - original obfuscated name: JetpackAtomic
package
{
   import particles.ParticleJetpackAtomic;
   
   public class JetpackAtomic extends Jetpack
   {
      
      public static var $type:String = "jetpack";
      
      public static var $dbName:String = "JetpackAtomic";
      
      public static var $thrustDescription:String = "Medium";
      
      public static var $refuelRateDescription:String = "Slow";
      
      public static var $totalFuel:Number = 300;
      
      public static var $consumptionRate:Number = 1;
      
      public static var $rechargeRate:Number = 0.4;
      
      public static var rechargeDelayStatic:Number = 0;
      
      public static var $thrust:Number = 1.5;
      
      public static var maxSpeed:Number = 8;
      
      public static var particleEffect:Class = ParticleJetpackAtomic;
      
      public static var $fullName:String = "Atomic Jetpack";
      
      public static var $group:String = "Jetpack";
      
      public static var $matchCurrencyCost:Number = 2000;
      
      public static var $icon:Class = IconJetpackAtomic;
      
      public function JetpackAtomic()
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

