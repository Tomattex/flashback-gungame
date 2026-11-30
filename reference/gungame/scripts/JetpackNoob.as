// Readable reference copy - original obfuscated name: JetpackNoob
package
{
   import particles.ParticleJetpackStandard;
   
   public class JetpackNoob extends Jetpack
   {
      
      public static var $type:String = "jetpack";
      
      public static var $dbName:String = "JetpackNoob";
      
      public static var $thrustDescription:String = "Very low";
      
      public static var $refuelRateDescription:String = "Medium";
      
      public static var $totalFuel:Number = 50;
      
      public static var $consumptionRate:Number = 1;
      
      public static var $rechargeRate:Number = 0.5;
      
      public static var rechargeDelayStatic:Number = 0;
      
      public static var $thrust:Number = 1.4;
      
      public static var maxSpeed:Number = 7;
      
      public static var particleEffect:Class = ParticleJetpackStandard;
      
      public static var $fullName:String = "OLD first jetpack";
      
      public static var $group:String = "Jetpack";
      
      public static var $matchCurrencyCost:Number = 50;
      
      public static var $icon:Class = IconJetpackFirst;
      
      public function JetpackNoob()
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

