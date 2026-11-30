// Readable reference copy - original obfuscated name: §_-hn§.§_-FM§
package network
{
   import fl.controls.DataGrid;
   import fl.controls.listClasses.CellRenderer;
   import fl.controls.listClasses.ICellRenderer;
   import flash.display.Bitmap;
   import flash.text.AntiAliasType;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.getDefinitionByName;
   
   public class RoomListCellRenderer extends CellRenderer implements ICellRenderer
   {
      
      private var _flagBitmap:Bitmap;
      
      public function RoomListCellRenderer()
      {
         super();
      }
      
      public static function getStyleDefinition() : Object
      {
         return CellRenderer.getStyleDefinition();
      }
      
      override protected function drawBackground() : void
      {
         if(data.friends == true)
         {
            setStyle("upSkin",RoomRowSkinFriends);
         }
         else if(_listData.index % 2 == 0)
         {
            setStyle("upSkin",RoomRowSkinEven);
         }
         else
         {
            setStyle("upSkin",RoomRowSkinOdd);
         }
         if(data.alreadyConnected == true)
         {
            setStyle("upSkin",RoomRowSkinConnected);
            this.mouseEnabled = false;
         }
         if(data.enabled == false)
         {
            this.mouseEnabled = false;
         }
         else
         {
            this.mouseEnabled = true;
         }
         super.drawBackground();
      }
      
      override protected function drawLayout() : void
      {
         var tf:TextFormat;
         var listOwner:DataGrid;
         var bmdClassString:String = null;
         var bmdClass:Class = null;
         if(this._flagBitmap)
         {
            removeChild(this._flagBitmap);
            this._flagBitmap = null;
         }
         if(textField.text.substr(0,4) == "iso:")
         {
            if(textField.text.length == 6)
            {
               try
               {
                  bmdClassString = textField.text.substr(4,2).toLowerCase() + "_gif";
                  bmdClass = getDefinitionByName(bmdClassString) as Class;
                  this._flagBitmap = new Bitmap(new bmdClass());
                  addChild(this._flagBitmap);
                  this._flagBitmap.y = 5;
               }
               catch(e:Error)
               {
               }
            }
            textField.htmlText = "";
         }
         else
         {
            textField.htmlText = textField.text;
            textField.antiAliasType = AntiAliasType.ADVANCED;
            textField.sharpness = 0;
            textField.thickness = 0;
            textField.embedFonts = true;
         }
         super.drawLayout();
         tf = new TextFormat();
         tf.align = TextFormatAlign.CENTER;
         listOwner = _listData.owner as DataGrid;
         if(listOwner.columns.length == 8)
         {
            if(_listData.column != 0 && _listData.column != 6)
            {
               textField.setTextFormat(tf);
            }
         }
      }
   }
}

