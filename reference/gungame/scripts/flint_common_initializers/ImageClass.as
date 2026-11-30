// Readable reference copy - original obfuscated name: §_-FV§.§_-UW§
package flint_common_initializers
{
   import org.flintparticles.common.utils.construct;
   
   public class ImageClass extends ImageInitializerBase
   {
      
      private var _imageClass:Class;
      
      private var _parameters:Array;
      
      public function ImageClass(param1:Class = null, param2:Array = null, param3:Boolean = false, param4:uint = 0)
      {
         super(param3);
         this._imageClass = param1;
         this._parameters = param2 ? param2 : [];
         if(param4 > 0)
         {
            this.fillPool(param4);
         }
      }
      
      public function get imageClass() : Class
      {
         return this._imageClass;
      }
      
      public function set imageClass(param1:Class) : void
      {
         this._imageClass = param1;
         if(_usePool)
         {
            clearPool();
         }
      }
      
      public function get parameters() : Array
      {
         return this._parameters;
      }
      
      public function set parameters(param1:Array) : void
      {
         this._parameters = param1;
         if(_usePool)
         {
            clearPool();
         }
      }
      
      override public function createImage() : Object
      {
         return construct(this._imageClass,this._parameters);
      }
   }
}

