// Readable reference copy - original obfuscated name: particles.ParticleJetpackAtomic
package particles
{
   import flint_twod_renderers.DisplayObjectRenderer;
   import flash.geom.Point;
   
   public class ParticleJetpackAtomic extends ParticleObject
   {
      
      public static var emitRateMin:Number = 60;
      
      public static var emitRateMax:Number = 60;
      
      public static var dotSize:Number = 2;
      
      public static var velocityXStatic:Number = 0;
      
      public static var velocityYStatic:Number = 150;
      
      public static var inheritVelocityStatic:Number = 0;
      
      public static var lifeMin:Number = 0.5;
      
      public static var lifeMax:Number = 3.5;
      
      public static var $colour1:Number = 4284940236;
      
      public static var $colour2:Number = 4284940032;
      
      public static var unusedParticleConfigA:Number = 0.5;
      
      public static var unusedParticleConfigB:Number = 1;
      
      public static var driftX:Number = 300;
      
      public static var driftY:Number = 200;
      
      public static var dragStatic:Number = 5;
      
      public static var alphaMinStatic:Number = 1;
      
      public static var alphaMaxStatic:Number = 1;
      
      public function ParticleJetpackAtomic(param1:DisplayObjectRenderer, param2:String, param3:Point, param4:Point)
      {
         super(param1,param2);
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
         createParticle(param3);
      }
   }
}

