// Readable reference copy - original obfuscated name: §_-FB§.§_-Wk§
package flint_common_emitters
{
   import flint_common_counters.ZeroCounter;
   import flint_common_counters.Counter;
   import flint_common_particles.ParticleFactory;
   import flint_common_particles.Particle;
   import flint_common_activities.Activity;
   import flint_common_initializers.Initializer;
   import flint_common_actions.Action;
   import flint_common_events.ParticleEvent;
   import flint_common_events.EmitterEvent;
   import flint_common_events.UpdateEvent;
   import flint_common_behaviours.Behaviour;
   import flash.events.EventDispatcher;
   import org.flintparticles.common.utils.FrameUpdater;
   
   public class Emitter extends EventDispatcher
   {
      
      protected var _particleFactory:ParticleFactory;
      
      protected var _initializers:Vector.<Initializer>;
      
      protected var _actions:Vector.<Action>;
      
      protected var _activities:Vector.<Activity>;
      
      protected var _particles:Array;
      
      protected var _counter:Counter;
      
      protected var _useInternalTick:Boolean = true;
      
      protected var _fixedFrameTime:Number = 0;
      
      protected var _running:Boolean = false;
      
      protected var _started:Boolean = false;
      
      protected var _updating:Boolean = false;
      
      protected var _maximumFrameTime:Number = 0.1;
      
      protected var _dispatchCounterComplete:Boolean = false;
      
      protected var _processLastFirst:Boolean = false;
      
      public function Emitter()
      {
         super();
         this._particles = [];
         this._actions = new Vector.<Action>();
         this._initializers = new Vector.<Initializer>();
         this._activities = new Vector.<Activity>();
         this._counter = new ZeroCounter();
      }
      
      public function get maximumFrameTime() : Number
      {
         return this._maximumFrameTime;
      }
      
      public function set maximumFrameTime(param1:Number) : void
      {
         this._maximumFrameTime = param1;
      }
      
      public function get initializers() : Vector.<Initializer>
      {
         return this._initializers;
      }
      
      public function set initializers(param1:Vector.<Initializer>) : void
      {
         var _loc2_:Initializer = null;
         for each(_loc2_ in this._initializers)
         {
            _loc2_.namespace1::removedFromEmitter(this);
         }
         this._initializers = param1.slice();
         this._initializers.sort(this.prioritySort);
         for each(_loc2_ in param1)
         {
            _loc2_.namespace1::addedToEmitter(this);
         }
      }
      
      public function addInitializer(param1:Initializer) : void
      {
         var _loc2_:uint = this._initializers.length;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._initializers[_loc3_].namespace1::priority < param1.namespace1::priority)
            {
               break;
            }
            _loc3_++;
         }
         this._initializers.splice(_loc3_,0,param1);
         param1.namespace1::addedToEmitter(this);
      }
      
      public function removeInitializer(param1:Initializer) : void
      {
         var _loc2_:int = this._initializers.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._initializers.splice(_loc2_,1);
            param1.namespace1::removedFromEmitter(this);
         }
      }
      
      public function hasInitializer(param1:Initializer) : Boolean
      {
         return this._initializers.indexOf(param1) != -1;
      }
      
      public function hasInitializerOfType(param1:Class) : Boolean
      {
         var _loc2_:uint = this._initializers.length;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._initializers[_loc3_] is param1)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function get actions() : Vector.<Action>
      {
         return this._actions;
      }
      
      public function set actions(param1:Vector.<Action>) : void
      {
         var _loc2_:Action = null;
         for each(_loc2_ in this._actions)
         {
            _loc2_.namespace1::removedFromEmitter(this);
         }
         this._actions = param1.slice();
         this._actions.sort(this.prioritySort);
         for each(_loc2_ in param1)
         {
            _loc2_.namespace1::addedToEmitter(this);
         }
      }
      
      public function addAction(param1:Action) : void
      {
         var _loc2_:uint = this._actions.length;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._actions[_loc3_].namespace1::priority < param1.namespace1::priority)
            {
               break;
            }
            _loc3_++;
         }
         this._actions.splice(_loc3_,0,param1);
         param1.namespace1::addedToEmitter(this);
      }
      
      public function removeAction(param1:Action) : void
      {
         var _loc2_:int = this._actions.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._actions.splice(_loc2_,1);
            param1.namespace1::removedFromEmitter(this);
         }
      }
      
      public function hasAction(param1:Action) : Boolean
      {
         return this._actions.indexOf(param1) != -1;
      }
      
      public function hasActionOfType(param1:Class) : Boolean
      {
         var _loc2_:uint = this._actions.length;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._actions[_loc3_] is param1)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function get activities() : Vector.<Activity>
      {
         return this._activities;
      }
      
      public function set activities(param1:Vector.<Activity>) : void
      {
         var _loc2_:Activity = null;
         for each(_loc2_ in this._activities)
         {
            _loc2_.namespace1::removedFromEmitter(this);
         }
         this._activities = param1.slice();
         this._activities.sort(this.prioritySort);
         for each(_loc2_ in this._activities)
         {
            _loc2_.namespace1::addedToEmitter(this);
         }
      }
      
      public function addActivity(param1:Activity) : void
      {
         var _loc2_:uint = this._activities.length;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._activities[_loc3_].namespace1::priority < param1.namespace1::priority)
            {
               break;
            }
            _loc3_++;
         }
         this._activities.splice(_loc3_,0,param1);
         param1.namespace1::addedToEmitter(this);
      }
      
      public function removeActivity(param1:Activity) : void
      {
         var _loc2_:int = this._activities.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._activities.splice(_loc2_,1);
            param1.namespace1::removedFromEmitter(this);
         }
      }
      
      public function hasActivity(param1:Activity) : Boolean
      {
         return this._activities.indexOf(param1) != -1;
      }
      
      public function hasActivityOfType(param1:Class) : Boolean
      {
         var _loc2_:uint = this._activities.length;
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_)
         {
            if(this._activities[_loc3_] is param1)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function get counter() : Counter
      {
         return this._counter;
      }
      
      public function set counter(param1:Counter) : void
      {
         this._counter = param1;
         if(this.running)
         {
            this._counter.namespace2::startEmitter(this);
         }
      }
      
      public function dispatchCounterComplete() : void
      {
         this._dispatchCounterComplete = true;
      }
      
      public function get useInternalTick() : Boolean
      {
         return this._useInternalTick;
      }
      
      public function set useInternalTick(param1:Boolean) : void
      {
         if(this._useInternalTick != param1)
         {
            this._useInternalTick = param1;
            if(this._started)
            {
               if(this._useInternalTick)
               {
                  FrameUpdater.instance.addEventListener(UpdateEvent.UPDATE,this.updateEventListener,false,0,true);
               }
               else
               {
                  FrameUpdater.instance.removeEventListener(UpdateEvent.UPDATE,this.updateEventListener);
               }
            }
         }
      }
      
      public function get fixedFrameTime() : Number
      {
         return this._fixedFrameTime;
      }
      
      public function set fixedFrameTime(param1:Number) : void
      {
         this._fixedFrameTime = param1;
      }
      
      public function get running() : Boolean
      {
         return this._running;
      }
      
      public function get particleFactory() : ParticleFactory
      {
         return this._particleFactory;
      }
      
      public function set particleFactory(param1:ParticleFactory) : void
      {
         this._particleFactory = param1;
      }
      
      public function get particles() : Vector.<Particle>
      {
         return Vector.<Particle>(this._particles);
      }
      
      public function set particles(param1:Vector.<Particle>) : void
      {
         this.killAllParticles();
         this.addParticles(param1,false);
      }
      
      public function get particlesArray() : Array
      {
         return this._particles;
      }
      
      protected function createParticle() : Particle
      {
         var _loc1_:Particle = this._particleFactory.namespace3::createParticle();
         var _loc2_:int = int(this._initializers.length);
         this.initParticle(_loc1_);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            Initializer(this._initializers[_loc3_]).namespace4::initialize(this,_loc1_);
            _loc3_++;
         }
         this._particles.push(_loc1_);
         if(hasEventListener(ParticleEvent.PARTICLE_CREATED))
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.PARTICLE_CREATED,_loc1_));
         }
         return _loc1_;
      }
      
      protected function initParticle(param1:Particle) : void
      {
      }
      
      public function addParticle(param1:Particle, param2:Boolean = false) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param2)
         {
            _loc3_ = int(this._initializers.length);
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               this._initializers[_loc4_].namespace4::initialize(this,param1);
               _loc4_++;
            }
         }
         this._particles.push(param1);
         if(hasEventListener(ParticleEvent.PARTICLE_ADDED))
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.PARTICLE_ADDED,param1));
         }
      }
      
      public function addParticles(param1:Vector.<Particle>, param2:Boolean = false) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc3_:int = int(param1.length);
         if(param2)
         {
            _loc5_ = int(this._initializers.length);
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc3_)
               {
                  this._initializers[_loc6_].namespace4::initialize(this,param1[_loc4_]);
                  _loc4_++;
               }
               _loc6_++;
            }
         }
         if(hasEventListener(ParticleEvent.PARTICLE_ADDED))
         {
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               this._particles.push(param1[_loc4_]);
               dispatchEvent(new ParticleEvent(ParticleEvent.PARTICLE_ADDED,param1[_loc4_]));
               _loc4_++;
            }
         }
         else
         {
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               this._particles.push(param1[_loc4_]);
               _loc4_++;
            }
         }
      }
      
      public function removeParticle(param1:Particle) : Boolean
      {
         var particle:Particle = param1;
         var index:int = this._particles.indexOf(particle);
         if(index != -1)
         {
            if(this._updating)
            {
               addEventListener(EmitterEvent.EMITTER_UPDATED,function(param1:EmitterEvent):void
               {
                  removeEventListener(EmitterEvent.EMITTER_UPDATED,arguments.callee);
                  removeParticle(particle);
               });
            }
            else
            {
               this._particles.splice(index,1);
               dispatchEvent(new ParticleEvent(ParticleEvent.PARTICLE_REMOVED,particle));
            }
            return true;
         }
         return false;
      }
      
      public function removeParticles(param1:Vector.<Particle>) : void
      {
         var i:int = 0;
         var len:int = 0;
         var index:int = 0;
         var particles:Vector.<Particle> = param1;
         if(this._updating)
         {
            addEventListener(EmitterEvent.EMITTER_UPDATED,function(param1:EmitterEvent):void
            {
               removeEventListener(EmitterEvent.EMITTER_UPDATED,arguments.callee);
               removeParticles(particles);
            });
         }
         else
         {
            i = 0;
            len = int(particles.length);
            while(i < len)
            {
               index = this._particles.indexOf(particles[i]);
               if(index != -1)
               {
                  this._particles.splice(index,1);
                  dispatchEvent(new ParticleEvent(ParticleEvent.PARTICLE_REMOVED,particles[i]));
               }
               i++;
            }
         }
      }
      
      public function killAllParticles() : void
      {
         var _loc2_:int = 0;
         var _loc1_:int = int(this._particles.length);
         if(hasEventListener(ParticleEvent.PARTICLE_DEAD))
         {
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.PARTICLE_DEAD,this._particles[_loc2_]));
               this._particleFactory.namespace3::disposeParticle(this._particles[_loc2_]);
               _loc2_++;
            }
         }
         else
         {
            _loc2_ = 0;
            while(_loc2_ < _loc1_)
            {
               this._particleFactory.namespace3::disposeParticle(this._particles[_loc2_]);
               _loc2_++;
            }
         }
         this._particles.length = 0;
      }
      
      public function start() : void
      {
         if(this._useInternalTick)
         {
            FrameUpdater.instance.addEventListener(UpdateEvent.UPDATE,this.updateEventListener,false,0,true);
         }
         this._started = true;
         this._running = true;
         var _loc1_:int = int(this._activities.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            Activity(this._activities[_loc2_]).namespace5::initialize(this);
            _loc2_++;
         }
         _loc1_ = int(this._counter.namespace2::startEmitter(this));
         _loc2_ = 0;
         while(_loc2_ < _loc1_)
         {
            this.createParticle();
            _loc2_++;
         }
      }
      
      private function updateEventListener(param1:UpdateEvent) : void
      {
         if(this._fixedFrameTime)
         {
            this.update(this._fixedFrameTime);
         }
         else
         {
            this.update(param1.time);
         }
      }
      
      public function update(param1:Number) : void
      {
         var _loc2_:* = 0;
         var _loc3_:Particle = null;
         var _loc5_:Action = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         if(!this._running)
         {
            return;
         }
         if(param1 > this._maximumFrameTime)
         {
            param1 = this._maximumFrameTime;
         }
         this._updating = true;
         var _loc4_:int = int(this._counter.namespace2::updateEmitter(this,param1));
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            this.createParticle();
            _loc2_++;
         }
         this.sortParticles();
         _loc4_ = int(this._activities.length);
         _loc2_ = 0;
         while(_loc2_ < _loc4_)
         {
            Activity(this._activities[_loc2_]).namespace5::update(this,param1);
            _loc2_++;
         }
         if(this._particles.length > 0)
         {
            _loc4_ = int(this._actions.length);
            _loc6_ = int(this._particles.length);
            if(this._processLastFirst)
            {
               _loc7_ = 0;
               while(_loc7_ < _loc4_)
               {
                  _loc5_ = this._actions[_loc7_];
                  _loc2_ = int(_loc6_ - 1);
                  while(_loc2_ >= 0)
                  {
                     _loc3_ = this._particles[_loc2_];
                     _loc5_.namespace6::update(this,_loc3_,param1);
                     _loc2_--;
                  }
                  _loc7_++;
               }
            }
            else
            {
               _loc7_ = 0;
               while(_loc7_ < _loc4_)
               {
                  _loc5_ = this._actions[_loc7_];
                  _loc2_ = 0;
                  while(_loc2_ < _loc6_)
                  {
                     _loc3_ = this._particles[_loc2_];
                     _loc5_.namespace6::update(this,_loc3_,param1);
                     _loc2_++;
                  }
                  _loc7_++;
               }
            }
            this._processLastFirst = !this._processLastFirst;
            if(hasEventListener(ParticleEvent.PARTICLE_DEAD))
            {
               _loc2_ = _loc6_;
               while(_loc2_--)
               {
                  _loc3_ = this._particles[_loc2_];
                  if(_loc3_.isDead)
                  {
                     this._particles.splice(_loc2_,1);
                     dispatchEvent(new ParticleEvent(ParticleEvent.PARTICLE_DEAD,_loc3_));
                     if(_loc3_.isDead)
                     {
                        this._particleFactory.namespace3::disposeParticle(_loc3_);
                     }
                  }
               }
            }
            else
            {
               _loc2_ = _loc6_;
               while(_loc2_--)
               {
                  _loc3_ = this._particles[_loc2_];
                  if(_loc3_.isDead)
                  {
                     this._particles.splice(_loc2_,1);
                     this._particleFactory.namespace3::disposeParticle(_loc3_);
                  }
               }
            }
         }
         else if(hasEventListener(EmitterEvent.EMITTER_EMPTY))
         {
            dispatchEvent(new EmitterEvent(EmitterEvent.EMITTER_EMPTY));
         }
         this._updating = false;
         if(hasEventListener(EmitterEvent.EMITTER_UPDATED))
         {
            dispatchEvent(new EmitterEvent(EmitterEvent.EMITTER_UPDATED));
         }
         if(this._dispatchCounterComplete)
         {
            this._dispatchCounterComplete = false;
            if(hasEventListener(EmitterEvent.COUNTER_COMPLETE))
            {
               dispatchEvent(new EmitterEvent(EmitterEvent.COUNTER_COMPLETE));
            }
         }
      }
      
      protected function sortParticles() : void
      {
      }
      
      public function pause() : void
      {
         this._running = false;
      }
      
      public function resume() : void
      {
         this._running = true;
      }
      
      public function stop() : void
      {
         if(this._useInternalTick)
         {
            FrameUpdater.instance.removeEventListener(UpdateEvent.UPDATE,this.updateEventListener);
         }
         this._started = false;
         this._running = false;
         this.killAllParticles();
      }
      
      public function runAhead(param1:Number, param2:Number = 10) : void
      {
         var _loc3_:Number = this._maximumFrameTime;
         var _loc4_:Number = 1 / param2;
         this._maximumFrameTime = _loc4_;
         while(param1 > 0)
         {
            param1 -= _loc4_;
            this.update(_loc4_);
         }
         this._maximumFrameTime = _loc3_;
      }
      
      private function prioritySort(param1:Behaviour, param2:Behaviour) : Number
      {
         return param1.namespace1::priority - param2.namespace1::priority;
      }
   }
}

namespace namespace1 = "org.flintparticles.common.behaviours:Behaviour";
namespace namespace2 = "org.flintparticles.common.counters:Counter";
namespace namespace3 = "org.flintparticles.common.particles:ParticleFactory";
namespace namespace4 = "org.flintparticles.common.initializers:Initializer";
namespace namespace5 = "org.flintparticles.common.activities:Activity";
namespace namespace6 = "org.flintparticles.common.actions:Action";
