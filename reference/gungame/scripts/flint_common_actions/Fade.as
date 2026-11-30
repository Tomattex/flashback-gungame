// Readable reference copy - original obfuscated name: §_-a9§.§_-64§
package flint_common_actions
{
   import flint_common_particles.Particle;
   import flint_common_emitters.Emitter;
   
   public class Fade extends ActionBase
   {
      
      private var _diffAlpha:Number;
      
      private var _endAlpha:Number;
      
      public function Fade(param1:Number = 1, param2:Number = 0)
      {
         super();
         priority = -5;
         this._diffAlpha = param1 - param2;
         this._endAlpha = param2;
      }
      
      public function get startAlpha() : Number
      {
         return this._endAlpha + this._diffAlpha;
      }
      
      public function set startAlpha(param1:Number) : void
      {
         this._diffAlpha = param1 - this._endAlpha;
      }
      
      public function get endAlpha() : Number
      {
         return this._endAlpha;
      }
      
      public function set endAlpha(param1:Number) : void
      {
         this._diffAlpha = this._endAlpha + this._diffAlpha - param1;
         this._endAlpha = param1;
      }
      
      override public function update(param1:Emitter, param2:Particle, param3:Number) : void
      {
         var _loc4_:Number = this._endAlpha + this._diffAlpha * param2.energy;
         param2.color = param2.color & 0xFFFFFF | Math.round(_loc4_ * 255) << 24;
      }
   }
}

