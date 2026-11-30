// Readable reference copy - original obfuscated name: particles.§_-GH§
package particles
{
   import flint_twod_renderers.DisplayObjectRenderer;
   import flash.geom.Point;
   
   public class ParticleBottleRocketSparks extends ParticleObject
   {
      
      public static var steadyEmission:Boolean = false;
      
      public static var emitRateMin:Number = 70;
      
      public static var emitRateMax:Number = 70;
      
      public static var dotSize:Number = 3;
      
      public static var velocityXStatic:Number = 0;
      
      public static var velocityYStatic:Number = 0;
      
      public static var inheritVelocityStatic:Number = 0;
      
      public static var lifeMin:Number = 0.5;
      
      public static var lifeMax:Number = 1;
      
      public static var $colour1:Number = 4294967040;
      
      public static var $colour2:Number = 4291559424;
      
      public static var unusedParticleConfigA:Number = 1;
      
      public static var unusedParticleConfigB:Number = 1;
      
      public static var driftX:Number = 0;
      
      public static var driftY:Number = 0;
      
      public static var dragStatic:Number = 3;
      
      public static var alphaMinStatic:Number = 1;
      
      public static var alphaMaxStatic:Number = 1;
      
      public static var useGravity:Boolean = true;
      
      public static var positionSpread:Number = 0;
      
      public static var radialBurstStatic:Boolean = true;
      
      public function ParticleBottleRocketSparks(param1:DisplayObjectRenderer, param2:String, param3:Point, param4:Point)
      {
         super(param1,param2);
         _steady = steadyEmission;
         rateMin = emitRateMin;
         rateMax = emitRateMax;
         dotRadius = dotSize;
         baseVelocityX = velocityXStatic;
         baseVelocityY = velocityYStatic;
         lifetimeMin = lifeMin;
         lifetimeMax = lifeMax;
         _colour1 = $colour1;
         _colour2 = $colour2;
         unusedParticleSettingA = unusedParticleConfigA;
         unusedParticleSettingB = unusedParticleConfigB;
         randomDriftX = driftX;
         randomDriftY = driftY;
         linearDrag = dragStatic;
         alphaMin = alphaMinStatic;
         alphaMax = alphaMaxStatic;
         _vector = param4;
         inheritVelocity = inheritVelocityStatic;
         _gravity = useGravity;
         positionSpreadRadius = positionSpread;
         radialBurst = radialBurstStatic;
         createParticle(param3);
      }
   }
}

