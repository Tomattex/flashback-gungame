// Readable reference copy - original obfuscated name: §_-Hy§
package
{
   import dynamicflash_util.Base64;
   
   public class ProtectedNumber
   {
      
      private var encodedValue:String;
      
      public function ProtectedNumber(param1:Number = 0)
      {
         super();
         this.encodedValue = Base64.encode(String(param1));
      }
      
      public function get real() : Number
      {
         return Number(Base64.decode(this.encodedValue));
      }
      
      public function set real(param1:Number) : *
      {
         this.encodedValue = Base64.encode(String(param1));
      }
   }
}

