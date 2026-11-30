// Readable reference copy - original obfuscated name: particles.§_-Pa§
package particles
{
   import flint_twod_renderers.DisplayObjectRenderer;
   import flint_common_counters.Blast;
   import flint_common_displayobjects.Star;
   import flint_twod_actions.Move;
   import flint_common_initializers.Lifetime;
   import flint_common_initializers.ScaleImageInit;
   import flint_common_initializers.ImageClass;
   import flint_common_initializers.ColorInit;
   import flint_common_initializers.AlphaInit;
   import flint_twod_zones.LineZone;
   import flint_twod_initializers.Position;
   import flint_twod_initializers.Velocity;
   import flint_twod_initializers.Rotation;
   import flint_twod_initializers.RotateVelocity;
   import flint_common_actions.Fade;
   import flint_common_actions.Age;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class ParticleFlagRespawnBlue extends ParticleObject
   {
      
      public static var steadyEmission:Boolean = false;
      
      public static var emitRateMin:Number = 15;
      
      public static var emitRateMax:Number = 15;
      
      public static var dotSize:Number = 1;
      
      public static var velocityXStatic:Number = 0;
      
      public static var velocityYStatic:Number = 0;
      
      public static var inheritVelocityStatic:Number = 5;
      
      public static var lifeMin:Number = 0.2;
      
      public static var lifeMax:Number = 0.5;
      
      public static var $colour1:Number = 4287192645;
      
      public static var $colour2:Number = 4289364271;
      
      public static var unusedParticleConfigA:Number = 0.5;
      
      public static var unusedParticleConfigB:Number = 1;
      
      public static var driftX:Number = 1500;
      
      public static var driftY:Number = 1500;
      
      public static var dragStatic:Number = 4;
      
      public static var alphaMinStatic:Number = 1;
      
      public static var alphaMaxStatic:Number = 1;
      
      public static var useGravity:Boolean = true;
      
      public static var positionSpread:Number = 0;
      
      public static var spawnZoneLeft:Number = 5;
      
      public static var spawnZoneTop:Number = 10;
      
      public static var spawnZoneRight:Number = 25;
      
      public static var spawnZoneBottom:Number = 50;
      
      public function ParticleFlagRespawnBlue(param1:DisplayObjectRenderer, param2:String, param3:Point, param4:Point)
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
         this.createParticle(param3);
      }
      
      override protected function createParticle(param1:Point) : *
      {
         if(!_vector)
         {
            _vector = new Point(0,0);
         }
         _emitter.counter = new Blast(40);
         expiryTime = getTimer() + lifetimeMax * 1000;
         var _loc2_:Move = new Move();
         var _loc3_:Age = new Age();
         var _loc4_:Fade = new Fade(1,0);
         emitter.addAction(_loc2_);
         emitter.addAction(_loc3_);
         emitter.addAction(_loc4_);
         var _loc5_:AlphaInit = new AlphaInit(1,1);
         var _loc6_:Rotation = new Rotation(0,0);
         var _loc7_:RotateVelocity = new RotateVelocity(0,0);
         var _loc8_:ScaleImageInit = new ScaleImageInit(1,1);
         var _loc9_:Position = new Position(new LineZone(new Point(0,38),new Point(32,38)));
         var _loc10_:Velocity = new Velocity(new LineZone(new Point(0,-90),new Point(0,-140)));
         var _loc11_:ImageClass = new ImageClass(Star,[2.7,16777215,"normal"]);
         var _loc12_:Lifetime = new Lifetime(0.2,0.5);
         var _loc13_:ColorInit = new ColorInit(4278190335,4278242559);
         emitter.addInitializer(_loc5_);
         emitter.addInitializer(_loc6_);
         emitter.addInitializer(_loc7_);
         emitter.addInitializer(_loc8_);
         emitter.addInitializer(_loc9_);
         emitter.addInitializer(_loc10_);
         emitter.addInitializer(_loc11_);
         emitter.addInitializer(_loc12_);
         emitter.addInitializer(_loc13_);
         _emitter.addInitializer(rotationInit);
         particleRenderer.addEmitter(_emitter);
         this.position = param1;
         _emitter.start();
      }
   }
}

