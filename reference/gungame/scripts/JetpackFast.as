// Readable reference copy - original obfuscated name: JetpackFast
package
{
   import particles.ParticleJetpackFast;
   
   public class JetpackFast extends Jetpack
   {
      
      public static var $type:String = "jetpack";
      
      public static var $dbName:String = "JetpackFast";
      
      public static var $thrustDescription:String = "High";
      
      public static var $refuelRateDescription:String = "Slow";
      
      public static var $totalFuel:Number = 75;
      
      public static var $consumptionRate:Number = 1;
      
      public static var $rechargeRate:Number = 0.4;
      
      public static var rechargeDelayStatic:Number = 0;
      
      public static var $thrust:Number = 2;
      
      public static var maxSpeed:Number = 12;
      
      public static var particleEffect:Class = ParticleJetpackFast;
      
      public static var $fullName:String = "Swiftpack";
      
      public static var $group:String = "Jetpack";
      
      public static var $matchCurrencyCost:Number = 500;
      
      public static var $icon:Class = IconJetpackFast;
      
      public function JetpackFast()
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

