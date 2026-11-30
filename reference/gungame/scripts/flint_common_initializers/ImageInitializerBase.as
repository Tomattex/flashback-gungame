// Readable reference copy - original obfuscated name: §_-FV§.§_-iM§
package flint_common_initializers
{
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   import flint_common_events.ParticleEvent;
   
   public class ImageInitializerBase extends InitializerBase
   {
      
      protected var _usePool:Boolean;
      
      protected var _pool:Array;
      
      protected var _emitters:Array;
      
      public function ImageInitializerBase(param1:Boolean = false, param2:uint = 0)
      {
         super();
         this._usePool = param1;
         this._emitters = new Array();
         if(this._usePool)
         {
            this.clearPool();
            if(param2)
            {
               this.fillPool(param2);
            }
         }
      }
      
      public function clearPool() : void
      {
         this._pool = new Array();
      }
      
      override public function addedToEmitter(param1:Emitter) : void
      {
         this._emitters.push(param1);
         if(this._usePool)
         {
            param1.addEventListener(ParticleEvent.PARTICLE_DEAD,this.particleDead,false,-1000,true);
         }
      }
      
      private function particleDead(param1:ParticleEvent) : void
      {
         if(param1.particle.isDead && Boolean(param1.particle.dictionary[this]))
         {
            this._pool.push(param1.particle.image);
            delete param1.particle.dictionary[this];
         }
      }
      
      override public function removedFromEmitter(param1:Emitter) : void
      {
         param1.removeEventListener(ParticleEvent.PARTICLE_DEAD,this.particleDead);
         var _loc2_:int = this._emitters.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._emitters.splice(_loc2_,1);
         }
      }
      
      public function fillPool(param1:uint) : void
      {
         if(!this._usePool)
         {
            return;
         }
         if(this._pool.length > 0)
         {
            this._pool = new Array(param1);
         }
         var _loc2_:int = 0;
         while(_loc2_ < param1)
         {
            this._pool[_loc2_] = this.createImage();
            _loc2_++;
         }
      }
      
      public function get usePool() : Boolean
      {
         return this._usePool;
      }
      
      public function set usePool(param1:Boolean) : void
      {
         var _loc2_:Emitter = null;
         if(this._usePool != param1)
         {
            this._usePool = param1;
            if(this._usePool)
            {
               for each(_loc2_ in this._emitters)
               {
                  _loc2_.addEventListener(ParticleEvent.PARTICLE_DEAD,this.particleDead,false,-1000,true);
               }
            }
            else
            {
               for each(_loc2_ in this._emitters)
               {
                  _loc2_.removeEventListener(ParticleEvent.PARTICLE_DEAD,this.particleDead);
               }
            }
         }
      }
      
      public function createImage() : Object
      {
         throw new Error("Image initializer must override the createImage method.");
      }
      
      override public function initialize(param1:Emitter, param2:Particle) : void
      {
         if(this._usePool)
         {
            if(this._pool.length > 0)
            {
               param2.image = this._pool.shift();
            }
            else
            {
               param2.image = this.createImage();
            }
            param2.dictionary[this] = true;
         }
         else
         {
            param2.image = this.createImage();
         }
      }
   }
}

