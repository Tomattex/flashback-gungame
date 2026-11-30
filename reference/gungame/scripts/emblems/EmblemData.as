// Readable reference copy - original obfuscated name: §_-R8§.EmblemData
package emblems
{
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class EmblemData implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("EmblemData",EmblemData);
      
      public var emblemLayers:Array;
      
      public function EmblemData()
      {
         super();
         this.emblemLayers = new Array();
      }
      
      public function clearLayer(param1:Number) : *
      {
         this.emblemLayers[param1] = null;
      }
      
      public function swapLayers(param1:Number, param2:Number) : *
      {
         var _loc3_:EmblemDataLayer = this.emblemLayers[param1];
         this.emblemLayers[param1] = this.emblemLayers[param2];
         this.emblemLayers[param2] = _loc3_;
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeShort(this.emblemLayers.length);
         var _loc2_:* = 0;
         while(_loc2_ < this.emblemLayers.length)
         {
            param1.writeObject(this.emblemLayers[_loc2_]);
            _loc2_++;
         }
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         var _loc2_:Number = param1.readShort();
         var _loc3_:* = 0;
         while(_loc3_ < _loc2_)
         {
            this.emblemLayers.push(param1.readObject());
            _loc3_++;
         }
      }
      
      public function clone() : EmblemData
      {
         var _loc1_:EmblemData = new EmblemData();
         var _loc2_:* = 0;
         while(_loc2_ < this.emblemLayers.length)
         {
            if(this.emblemLayers[_loc2_])
            {
               _loc1_.emblemLayers[_loc2_] = this.emblemLayers[_loc2_].clone();
            }
            _loc2_++;
         }
         return _loc1_;
      }
   }
}

