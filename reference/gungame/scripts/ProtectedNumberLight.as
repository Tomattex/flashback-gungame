// Readable reference copy - original obfuscated name: §_-lR§
package
{
   public class ProtectedNumberLight
   {
      
      private var encodedValue:String;
      
      public function ProtectedNumberLight(param1:Number = 0)
      {
         super();
         this.encodedValue = "d" + String(param1);
      }
      
      public function get real() : Number
      {
         return Number(this.encodedValue.slice(1));
      }
      
      public function set real(param1:Number) : *
      {
         this.encodedValue = "d" + String(param1);
      }
   }
}

