// Readable reference copy - original obfuscated name: §_-DB§.§_-Mz§
package flint_twod_actions
{
   import flint_twod_particles.Particle2D;
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   import flint_common_actions.ActionBase;
   
   public class RandomDrift extends ActionBase
   {
      
      private var _sizeX:Number;
      
      private var _sizeY:Number;
      
      public function RandomDrift(param1:Number = 0, param2:Number = 0)
      {
         super();
         this.driftAmountX = param1;
         this.driftAmountY = param2;
      }
      
      public function get driftAmountX() : Number
      {
         return this._sizeX / 2;
      }
      
      public function set driftAmountX(param1:Number) : void
      {
         this._sizeX = param1 * 2;
      }
      
      public function get driftAmountY() : Number
      {
         return this._sizeY / 2;
      }
      
      public function set driftAmountY(param1:Number) : void
      {
         this._sizeY = param1 * 2;
      }
      
      override public function update(param1:Emitter, param2:Particle, param3:Number) : void
      {
         var _loc4_:Particle2D = null;
         _loc4_ = Particle2D(param2);
         _loc4_.velX += (Math.random() - 0.5) * this._sizeX * param3;
         _loc4_.velY += (Math.random() - 0.5) * this._sizeY * param3;
      }
   }
}

