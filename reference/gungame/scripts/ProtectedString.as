// Readable reference copy - original obfuscated name: §_-K0§
package
{
   import dynamicflash_util.Base64;
   
   public class ProtectedString
   {
      
      private var encodedValue:String;
      
      public function ProtectedString(param1:String = "")
      {
         super();
         this.encodedValue = Base64.encode(param1);
      }
      
      public function get real() : String
      {
         return Base64.decode(this.encodedValue);
      }
      
      public function set real(param1:String) : *
      {
         this.encodedValue = Base64.encode(param1);
      }
   }
}

