// Readable reference copy - original obfuscated name: Jetpack
package
{
   import flash.utils.getTimer;
   
   public class Jetpack
   {
      
      private var _fuelRemaining:ProtectedNumberLight = new ProtectedNumberLight();
      
      private var _fuelRemainingInt:ProtectedNumberLight = new ProtectedNumberLight();
      
      public var totalFuel:Number;
      
      public var consumptionRate:Number;
      
      public var rechargeRate:Number;
      
      public var rechargeDelay:Number;
      
      public var rechargeResumeTime:Number;
      
      public var thrust:Number;
      
      public var maxRiseSpeed:Number;
      
      public var particles:Class;
      
      public function Jetpack()
      {
         super();
      }
      
      public function consumeFuel() : Boolean
      {
         if(this._fuelRemaining.real < this.consumptionRate)
         {
            if(!this.rechargeResumeTime)
            {
               this.rechargeResumeTime = getTimer() + this.rechargeDelay;
            }
            return false;
         }
         this._fuelRemaining.real -= this.consumptionRate;
         if(this._fuelRemaining.real < 0)
         {
            this._fuelRemaining.real = 0;
         }
         this._fuelRemainingInt.real = Math.floor(this._fuelRemaining.real);
         return true;
      }
      
      public function rechargeFuel() : *
      {
         if(this._fuelRemaining.real < this.totalFuel)
         {
            this._fuelRemaining.real += this.rechargeRate;
         }
         if(this._fuelRemaining.real > this.totalFuel)
         {
         }
         this._fuelRemainingInt.real = Math.floor(this._fuelRemaining.real);
         this.rechargeResumeTime = undefined;
      }
      
      public function get fuelRemaining() : Number
      {
         return this._fuelRemaining.real;
      }
      
      public function get fuelRemainingInt() : Number
      {
         return this._fuelRemainingInt.real;
      }
      
      public function set fuelRemaining(param1:Number) : *
      {
         this._fuelRemaining.real = param1;
      }
      
      public function set fuelRemainingInt(param1:Number) : *
      {
         this._fuelRemainingInt.real = param1;
      }
   }
}

