// Readable reference copy - original obfuscated name: particles.§_-n9§
package particles
{
   import flint_twod_renderers.DisplayObjectRenderer;
   import flint_common_counters.Random;
   import flint_twod_actions.RandomDrift;
   import flint_twod_actions.LinearDrag;
   import flint_twod_actions.Move;
   import flint_common_initializers.Lifetime;
   import flint_common_initializers.ImageClass;
   import flint_common_initializers.AlphaInit;
   import flint_twod_zones.PointZone;
   import flint_twod_initializers.Position;
   import flint_twod_initializers.Velocity;
   import flint_common_actions.Fade;
   import flint_common_actions.Age;
   import flash.geom.Point;
   
   public class ParticleFireTrail extends ParticleObject
   {
      
      public static var emitRateMin:Number = 15;
      
      public static var emitRateMax:Number = 15;
      
      public static var dotSize:Number = 2;
      
      public static var velocityXStatic:Number = 0;
      
      public static var velocityYStatic:Number = 0;
      
      public static var inheritVelocityStatic:Number = 0;
      
      public static var lifeMin:Number = 0.2;
      
      public static var lifeMax:Number = 0.2;
      
      public static var $colour1:Number = 16711680;
      
      public static var $colour2:Number = 16750848;
      
      public static var unusedParticleConfigA:Number = 0.5;
      
      public static var unusedParticleConfigB:Number = 1;
      
      public static var driftX:Number = 50;
      
      public static var driftY:Number = 50;
      
      public static var dragStatic:Number = 5;
      
      public static var alphaMinStatic:Number = 1;
      
      public static var alphaMaxStatic:Number = 1;
      
      public static var rotateToMovementStatic:Boolean = true;
      
      public function ParticleFireTrail(param1:DisplayObjectRenderer, param2:String, param3:Point, param4:Point)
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
         rotateToMovement = rotateToMovementStatic;
         _vector = param4;
         inheritVelocity = inheritVelocityStatic;
         this.createParticle(param3);
      }
      
      override protected function createParticle(param1:Point) : *
      {
         _emitter.counter = new Random(rateMin,rateMax);
         var _loc2_:Move = new Move();
         var _loc3_:Age = new Age();
         var _loc4_:RandomDrift = new RandomDrift(randomDriftX,randomDriftY);
         var _loc5_:LinearDrag = new LinearDrag(linearDrag);
         _emitter.addAction(_loc2_);
         _emitter.addAction(_loc3_);
         _emitter.addAction(_loc4_);
         _emitter.addAction(_loc5_);
         _emitter.addAction(new Fade());
         var _loc6_:AlphaInit = new AlphaInit(0,0.3);
         var _loc7_:Lifetime = new Lifetime(lifetimeMin,lifetimeMax);
         var _loc8_:Position = new Position(new PointZone(new Point(5,10)));
         _emitter.addInitializer(new ImageClass(ParticleImageClip780));
         var _loc9_:Velocity = new Velocity(new PointZone(new Point(baseVelocityX,baseVelocityY)));
         _emitter.addInitializer(_loc7_);
         _emitter.addInitializer(_loc8_);
         _emitter.addInitializer(_loc9_);
         _emitter.addInitializer(rotationInit);
         _emitter.addInitializer(_loc6_);
         particleRenderer.addEmitter(_emitter);
         _emitter.start();
         _emitter.x = param1.x - 3;
         _emitter.y = param1.y - 10;
      }
   }
}

