// Readable reference copy - original obfuscated name: particles.§_-I5§
package particles
{
   import flint_twod_renderers.DisplayObjectRenderer;
   import flint_common_counters.Steady;
   import flint_common_displayobjects.Dot;
   import flint_twod_actions.RandomDrift;
   import flint_twod_actions.Accelerate;
   import flint_twod_actions.LinearDrag;
   import flint_twod_actions.Move;
   import flint_common_initializers.Lifetime;
   import flint_common_initializers.ScaleImageInit;
   import flint_common_initializers.ImageClass;
   import flint_common_initializers.ColorInit;
   import flint_common_initializers.AlphaInit;
   import flint_twod_zones.PointZone;
   import flint_twod_initializers.Position;
   import flint_twod_initializers.Velocity;
   import flint_twod_initializers.Rotation;
   import flint_twod_initializers.RotateVelocity;
   import flint_common_actions.Age;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class ParticleJetpackUnderwater extends ParticleObject
   {
      
      public static var emitRateMin:Number = 60;
      
      public static var emitRateMax:Number = 60;
      
      public static var dotSize:Number = 1.5;
      
      public static var velocityXStatic:Number = 0;
      
      public static var velocityYStatic:Number = 100;
      
      public static var inheritVelocityStatic:Number = 0;
      
      public static var lifeMin:Number = 0.1;
      
      public static var lifeMax:Number = 1.5;
      
      public static var $colour1:Number = 4290832362;
      
      public static var $colour2:Number = 4287077285;
      
      public static var unusedParticleConfigA:Number = 0.5;
      
      public static var unusedParticleConfigB:Number = 1;
      
      public static var driftX:Number = 500;
      
      public static var driftY:Number = 300;
      
      public static var dragStatic:Number = 5;
      
      public static var alphaMinStatic:Number = 1;
      
      public static var alphaMaxStatic:Number = 1;
      
      public function ParticleJetpackUnderwater(param1:DisplayObjectRenderer, param2:String, param3:Point, param4:Point)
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
         this.createParticle(param3);
      }
      
      override protected function createParticle(param1:Point) : *
      {
         if(!_vector)
         {
            _vector = new Point(0,0);
         }
         _emitter.counter = new Steady(60);
         if(!_steady)
         {
            expiryTime = getTimer() + lifetimeMax * 1000;
         }
         var _loc2_:Move = new Move();
         var _loc3_:Age = new Age();
         var _loc4_:RandomDrift = new RandomDrift(500,300);
         var _loc5_:Accelerate = new Accelerate(0,-100);
         var _loc6_:LinearDrag = new LinearDrag(4);
         emitter.addAction(_loc2_);
         emitter.addAction(_loc3_);
         emitter.addAction(_loc4_);
         emitter.addAction(_loc5_);
         emitter.addAction(_loc6_);
         var _loc7_:AlphaInit = new AlphaInit(1,1);
         var _loc8_:Rotation = new Rotation(0,0);
         var _loc9_:RotateVelocity = new RotateVelocity(0,0);
         var _loc10_:ScaleImageInit = new ScaleImageInit(1,1);
         var _loc11_:Position = new Position(new PointZone(new Point(5,10)));
         var _loc12_:Velocity = new Velocity(new PointZone(new Point(baseVelocityX,baseVelocityY)));
         var _loc13_:ImageClass = new ImageClass(Dot,[dotRadius,16777215,"normal"]);
         var _loc14_:Lifetime = new Lifetime(lifetimeMin,lifetimeMax);
         var _loc15_:ColorInit = new ColorInit(_colour1,_colour2);
         emitter.addInitializer(_loc7_);
         emitter.addInitializer(_loc8_);
         emitter.addInitializer(_loc9_);
         emitter.addInitializer(_loc10_);
         emitter.addInitializer(_loc11_);
         emitter.addInitializer(_loc12_);
         emitter.addInitializer(_loc13_);
         emitter.addInitializer(_loc14_);
         emitter.addInitializer(_loc15_);
         _emitter.addInitializer(rotationInit);
         particleRenderer.addEmitter(_emitter);
         this.position = param1;
         _emitter.start();
      }
   }
}

