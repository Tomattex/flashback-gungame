// Readable reference copy - original obfuscated name: SomeObject
package
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class SomeObject implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("SomeObject",SomeObject);
      
      private var i:int;
      
      public function SomeObject(param1:int = 0)
      {
         super();
         this.i = param1;
      }
      
      public function get value() : int
      {
         return this.i;
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.i = param1.readInt();
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeInt(this.i);
      }
   }
}

