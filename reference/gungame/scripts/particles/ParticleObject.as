// Readable reference copy - original obfuscated name: particles.ParticleObject
package particles
{
   import flint_twod_renderers.DisplayObjectRenderer;
   import flint_common_counters.Blast;
   import flint_common_counters.Random;
   import flint_common_counters.Steady;
   import flint_common_displayobjects.RadialDot;
   import flint_twod_actions.RandomDrift;
   import flint_twod_actions.Accelerate;
   import flint_twod_actions.LinearDrag;
   import flint_twod_actions.Move;
   import flint_common_initializers.Lifetime;
   import flint_common_initializers.ImageClass;
   import flint_common_initializers.ColorInit;
   import flint_common_initializers.AlphaInit;
   import flint_twod_emitters.Emitter2D;
   import flint_twod_zones.PointZone;
   import flint_twod_zones.DiscSectorZone;
   import flint_twod_initializers.Position;
   import flint_twod_initializers.Velocity;
   import flint_twod_initializers.Rotation;
   import flint_common_actions.Fade;
   import flint_common_actions.Age;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class ParticleObject extends Sprite
   {
      
      public static var unusedParticleStatic15:Number = 15;
      
      public static var unusedParticleStatic600:Number = 600;
      
      protected var _emitter:Emitter2D = new Emitter2D();
      
      protected var _steady:Boolean = true;
      
      protected var rateMin:Number = 60;
      
      protected var rateMax:Number = 60;
      
      protected var dotRadius:Number = 1.5;
      
      protected var baseVelocityX:Number = 0;
      
      protected var baseVelocityY:Number = 200;
      
      protected var inheritVelocity:Number = 0;
      
      protected var lifetimeMin:Number = 0.1;
      
      protected var lifetimeMax:Number = 2.5;
      
      protected var _colour1:Number = 4294901760;
      
      protected var _colour2:Number = 4294967040;
      
      protected var unusedParticleSettingA:Number = 0.5;
      
      protected var unusedParticleSettingB:Number = 1;
      
      protected var randomDriftX:Number = 500;
      
      protected var randomDriftY:Number = 300;
      
      protected var linearDrag:Number = 5;
      
      protected var alphaMin:Number = 1;
      
      protected var alphaMax:Number = 1;
      
      protected var rotateToMovement:Boolean = false;
      
      protected var _vector:Point = null;
      
      protected var _gravity:Boolean = false;
      
      protected var radialBurst:Boolean = false;
      
      protected var _particleIdentifier:String;
      
      protected var particleRenderer:DisplayObjectRenderer;
      
      public var expiryTime:Number = Infinity;
      
      public var hidden:Boolean = false;
      
      protected var rotationInit:Rotation = new Rotation(0);
      
      protected var velocityInit:Velocity;
      
      protected var positionSpreadRadius:Number = 0;
      
      public function ParticleObject(param1:DisplayObjectRenderer, param2:String)
      {
         super();
         this._particleIdentifier = param2;
         this.particleRenderer = param1;
      }
      
      protected function createParticle(param1:Point) : *
      {
         var _loc9_:Accelerate = null;
         var _loc10_:Position = null;
         if(!this._steady)
         {
            this.expiryTime = getTimer() + this.lifetimeMax * 1000;
         }
         if(!this._vector)
         {
            this._vector = new Point(0,0);
         }
         if(this._steady)
         {
            this._emitter.counter = new Random(this.rateMin,this.rateMax);
         }
         else
         {
            this._emitter.counter = new Blast(this.rateMax);
         }
         var _loc2_:Move = new Move();
         var _loc3_:Age = new Age();
         var _loc4_:RandomDrift = new RandomDrift(this.randomDriftX,this.randomDriftY);
         var _loc5_:LinearDrag = new LinearDrag(this.linearDrag);
         this._emitter.addAction(_loc2_);
         this._emitter.addAction(_loc3_);
         this._emitter.addAction(_loc4_);
         this._emitter.addAction(_loc5_);
         this._emitter.addAction(new Fade());
         if(this._gravity)
         {
            _loc9_ = new Accelerate(0,300);
            this._emitter.addAction(_loc9_);
         }
         var _loc6_:AlphaInit = new AlphaInit(this.alphaMin,this.alphaMax);
         var _loc7_:Lifetime = new Lifetime(this.lifetimeMin,this.lifetimeMax);
         if(this.positionSpreadRadius == 0)
         {
            _loc10_ = new Position(new PointZone(new Point(5,10)));
         }
         else
         {
            _loc10_ = new Position(new DiscSectorZone(new Point(5,10),this.positionSpreadRadius,0,360,0));
         }
         var _loc8_:ColorInit = new ColorInit(this._colour1,this._colour2);
         this._emitter.addInitializer(new ImageClass(RadialDot,[this.dotRadius]));
         this.velocityInit = new Velocity(new PointZone(new Point(this.baseVelocityX + this._vector.x * this.inheritVelocity,this.baseVelocityY + this._vector.y * this.inheritVelocity)));
         if(this.radialBurst)
         {
            this.velocityInit = new Velocity(new DiscSectorZone(new Point(0,0),300,50,0,2 * Math.PI));
         }
         else
         {
            this.velocityInit = new Velocity(new PointZone(new Point(this.baseVelocityX + this._vector.x * this.inheritVelocity,this.baseVelocityY + this._vector.y * this.inheritVelocity)));
         }
         this._emitter.addInitializer(_loc6_);
         this._emitter.addInitializer(_loc7_);
         this._emitter.addInitializer(_loc10_);
         this._emitter.addInitializer(_loc8_);
         this._emitter.addInitializer(this.velocityInit);
         this._emitter.addInitializer(this.rotationInit);
         this.particleRenderer.addEmitter(this._emitter);
         this.position = param1;
         this._emitter.start();
      }
      
      public function stopCreatingNewParticles() : *
      {
         this._emitter.counter = new Steady(0);
      }
      
      public function destroy() : *
      {
      }
      
      public function resumeCreatingNewParticles() : *
      {
         this._emitter.counter = new Random(this.rateMin,this.rateMax);
      }
      
      public function get particleIdentifier() : String
      {
         return this._particleIdentifier;
      }
      
      public function set position(param1:Point) : *
      {
         var _loc2_:Point = null;
         var _loc3_:Point = null;
         var _loc4_:Point = null;
         var _loc5_:Number = NaN;
         if(this.rotateToMovement)
         {
            _loc2_ = new Point(this.emitter.x,this.emitter.y);
            _loc3_ = new Point(param1.x - 6,param1.y - 10);
            _loc4_ = new Point(_loc3_.x - this.emitter.x,_loc3_.y - this.emitter.y);
            _loc5_ = Math.atan2(_loc4_.y,_loc4_.x);
            this._emitter.removeInitializer(this.rotationInit);
            this.rotationInit = new Rotation(_loc5_);
            this._emitter.addInitializer(this.rotationInit);
         }
         this.emitter.x = param1.x - 6;
         this.emitter.y = param1.y - 10;
      }
      
      public function set velocity(param1:Point) : *
      {
         this._emitter.removeInitializer(this.velocityInit);
         if(!this._vector)
         {
            this._vector = new Point(0,0);
         }
         this._vector.x = param1.x;
         this._vector.y = param1.y;
         this.velocityInit = new Velocity(new PointZone(new Point(this.baseVelocityX + this._vector.x * this.inheritVelocity,this.baseVelocityY + this._vector.y * this.inheritVelocity)));
         this._emitter.addInitializer(this.velocityInit);
      }
      
      public function get position() : Point
      {
         return new Point(this.emitter.x,this.emitter.y);
      }
      
      public function get emitter() : Emitter2D
      {
         return this._emitter;
      }
      
      public function get steady() : Boolean
      {
         return this._steady;
      }
   }
}

