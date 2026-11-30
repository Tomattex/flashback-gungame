// Readable reference copy - original obfuscated name: particles.§_-E3§
package particles
{
   import flint_twod_renderers.*;
   import events.*;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.utils.*;
   
   public class ParticleManager extends MovieClip
   {
      
      public static var STOP_LINGER_MS:Number = 3000;
      
      public static var offscreenMargin:int = 200;
      
      private var activeParticles:Object;
      
      private var gameWorld:GameWorld;
      
      private var _gameLayers:GameWorldLayers;
      
      private var cameraPosition:Point;
      
      private var particleRenderer:DisplayObjectRenderer;
      
      private var anonymousParticleCounter:Number = 0;
      
      public function ParticleManager(param1:GameWorld, param2:GameWorldLayers)
      {
         super();
         this.gameWorld = param1;
         this._gameLayers = param2;
         this.activeParticles = new Object();
         this.cameraPosition = this.gameWorld.gameCamera.cameraViewPosition;
         this.particleRenderer = new DisplayObjectRenderer();
         this._gameLayers.particles.addChild(this.particleRenderer);
         this.gameWorld.addEventListener(ParticleEvent.START_PARTICLE,this.handleParticleStart,false,0,true);
         this.gameWorld.addEventListener(ParticleEvent.STOP_PARTICLE,this.handleParticleStop,false,0,true);
         this.gameWorld.addEventListener(ParticleEvent.DELETE_PARTICLE,this.handleParticleDelete,false,0,true);
         this.gameWorld.addEventListener(ParticleEvent.MOVE_PARTICLE,this.handleParticleMove,false,0,true);
         addEventListener(Event.ENTER_FRAME,this.onEnterFrameExpireParticles,false,0,true);
      }
      
      public function destroy() : *
      {
         var _loc1_:* = undefined;
         this.gameWorld.removeEventListener(ParticleEvent.START_PARTICLE,this.handleParticleStart);
         this.gameWorld.removeEventListener(ParticleEvent.STOP_PARTICLE,this.handleParticleStop);
         this.gameWorld.removeEventListener(ParticleEvent.MOVE_PARTICLE,this.handleParticleMove);
         this.gameWorld.removeEventListener(ParticleEvent.DELETE_PARTICLE,this.handleParticleDelete);
         removeEventListener(Event.ENTER_FRAME,this.onEnterFrameExpireParticles);
         this.gameWorld = null;
         this._gameLayers = null;
         for(_loc1_ in this.activeParticles)
         {
            this.particleRenderer.removeEmitter(this.activeParticles[_loc1_].emitter);
            this.activeParticles[_loc1_] = null;
            delete this.activeParticles[_loc1_];
         }
         this.particleRenderer = null;
      }
      
      private function handleParticleStart(param1:ParticleEvent) : *
      {
         if(!param1.particleIdentifier)
         {
            param1.particleIdentifier = "noIdentifier" + String(this.anonymousParticleCounter);
            ++this.anonymousParticleCounter;
         }
         var _loc2_:Boolean = false;
         if(this.activeParticles[param1.particleIdentifier])
         {
            if(this.activeParticles[param1.particleIdentifier].steady)
            {
               this.activeParticles[param1.particleIdentifier].expiryTime = Infinity;
               this.activeParticles[param1.particleIdentifier].resumeCreatingNewParticles();
            }
            this.activeParticles[param1.particleIdentifier].position = param1.particlePosition;
            _loc2_ = true;
         }
         if(!_loc2_ && param1.particleLevel <= Settings.particleDetailLevel)
         {
            this.activeParticles[param1.particleIdentifier] = new param1.particleClass(this.particleRenderer,param1.particleIdentifier,param1.particlePosition,param1.particleVelocity);
            this.updateParticleVisibility(param1.particleIdentifier);
         }
      }
      
      private function handleParticleStop(param1:ParticleEvent) : *
      {
         if(!param1.particleIdentifier)
         {
            throw new Error("Error! In order to stop a particle you must provide a particleIdentifer value");
         }
         if(this.activeParticles[param1.particleIdentifier])
         {
            this.activeParticles[param1.particleIdentifier].stopCreatingNewParticles();
            this.activeParticles[param1.particleIdentifier].expiryTime = getTimer() + STOP_LINGER_MS;
         }
      }
      
      private function handleParticleDelete(param1:ParticleEvent) : *
      {
         if(this.activeParticles[param1.particleIdentifier])
         {
            this.activeParticles[param1.particleIdentifier].stopCreatingNewParticles();
            this.particleRenderer.removeEmitter(this.activeParticles[param1.particleIdentifier].emitter);
            this.activeParticles[param1.particleIdentifier].destroy();
            this.activeParticles[param1.particleIdentifier] = null;
            delete this.activeParticles[param1.particleIdentifier];
         }
      }
      
      private function onEnterFrameExpireParticles(param1:Event) : *
      {
         var _loc3_:* = undefined;
         var _loc2_:int = getTimer();
         for(_loc3_ in this.activeParticles)
         {
            if(this.activeParticles[_loc3_].expiryTime < _loc2_)
            {
               this.particleRenderer.removeEmitter(this.activeParticles[_loc3_].emitter);
               this.activeParticles[_loc3_].destroy();
               this.activeParticles[_loc3_] = null;
               delete this.activeParticles[_loc3_];
            }
            else
            {
               this.updateParticleVisibility(_loc3_);
            }
         }
      }
      
      private function handleParticleMove(param1:ParticleEvent) : *
      {
         if(!param1.particleIdentifier || !param1.particlePosition)
         {
            throw new Error("Error! In order to move a particle you must provide a particleIntentifier value and a particlePosition.");
         }
         if(this.activeParticles[param1.particleIdentifier])
         {
            this.activeParticles[param1.particleIdentifier].position = param1.particlePosition;
            if(param1.particleVelocity)
            {
               this.activeParticles[param1.particleIdentifier].velocity = param1.particleVelocity;
            }
         }
      }
      
      private function updateParticleVisibility(param1:String) : *
      {
         if(this.activeParticles[param1].position.x < this.cameraPosition.x - offscreenMargin || this.activeParticles[param1].position.y < this.cameraPosition.y - offscreenMargin || this.activeParticles[param1].position.x > this.cameraPosition.x + offscreenMargin + 800 || this.activeParticles[param1].position.y > this.cameraPosition.y + offscreenMargin + 500)
         {
            if(!this.activeParticles[param1].hidden)
            {
               this.activeParticles[param1].stopCreatingNewParticles();
               this.activeParticles[param1].hidden = true;
            }
         }
         else if(Boolean(this.activeParticles[param1].hidden) && this.activeParticles[param1].expiryTime == Infinity)
         {
            this.activeParticles[param1].resumeCreatingNewParticles();
            this.activeParticles[param1].hidden = false;
         }
      }
      
      public function hasParticle(param1:String) : Boolean
      {
         if(this.activeParticles[param1])
         {
            return true;
         }
         return false;
      }
   }
}

