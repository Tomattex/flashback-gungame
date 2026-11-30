// Readable reference copy - original obfuscated name: §_-R8§.EmblemDataLayer
package emblems
{
   import flash.geom.Point;
   import flash.net.registerClassAlias;
   import flash.utils.IDataInput;
   import flash.utils.IDataOutput;
   import flash.utils.IExternalizable;
   
   public class EmblemDataLayer implements IExternalizable
   {
      
      private static const CLASS_ALIAS_REGISTERED:* = registerClassAlias("EmblemDataLayer",EmblemDataLayer);
      
      public var vectorID:Number;
      
      public var scale:Number;
      
      public var color:Number;
      
      public var position:Point;
      
      public var rotation:Number;
      
      public var flipX:Boolean;
      
      public var flipY:Boolean;
      
      public function EmblemDataLayer(param1:Number = 1)
      {
         super();
         this.vectorID = param1;
         this.scale = 1;
         this.color = 16777215;
         this.position = new Point(200,200);
         this.rotation = 0;
         this.flipX = false;
         this.flipY = false;
      }
      
      public function writeExternal(param1:IDataOutput) : void
      {
         param1.writeShort(this.vectorID);
         param1.writeFloat(this.scale);
         param1.writeInt(this.color);
         param1.writeShort(this.position.x);
         param1.writeShort(this.position.y);
         param1.writeBoolean(this.flipX);
         param1.writeBoolean(this.flipY);
         param1.writeShort(this.rotation);
      }
      
      public function readExternal(param1:IDataInput) : void
      {
         this.vectorID = param1.readShort();
         this.scale = param1.readFloat();
         this.color = param1.readInt();
         this.position = new Point(param1.readShort(),param1.readShort());
         this.flipX = param1.readBoolean();
         this.flipY = param1.readBoolean();
         this.rotation = param1.readShort();
      }
      
      public function clone() : EmblemDataLayer
      {
         var _loc1_:EmblemDataLayer = new EmblemDataLayer();
         _loc1_.vectorID = this.vectorID;
         _loc1_.scale = this.scale;
         _loc1_.color = this.color;
         _loc1_.position = new Point(this.position.x,this.position.y);
         _loc1_.rotation = this.rotation;
         _loc1_.flipX = this.flipX;
         _loc1_.flipY = this.flipY;
         return _loc1_;
      }
   }
}

