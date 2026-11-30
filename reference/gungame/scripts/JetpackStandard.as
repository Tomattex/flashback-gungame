// Readable reference copy - original obfuscated name: JetpackStandard
package
{
   import particles.ParticleJetpackStandard;
   
   public class JetpackStandard extends Jetpack
   {
      
      public static var $type:String = "jetpack";
      
      public static var $dbName:String = "JetpackStandard";
      
      public static var $thrustDescription:String = "Medium";
      
      public static var $refuelRateDescription:String = "Medium";
      
      public static var $totalFuel:Number = 100;
      
      public static var $consumptionRate:Number = 1;
      
      public static var $rechargeRate:Number = 0.5;
      
      public static var rechargeDelayStatic:Number = 0;
      
      public static var $thrust:Number = 1.5;
      
      public static var maxSpeed:Number = 8;
      
      public static var particleEffect:Class = ParticleJetpackStandard;
      
      public static var $fullName:String = "Standard Jetpack";
      
      public static var $group:String = "Jetpack";
      
      public static var $matchCurrencyCost:Number = 200;
      
      public static var $icon:Class = IconJetpackStandard;
      
      public function JetpackStandard()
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

