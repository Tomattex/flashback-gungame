// Readable reference copy - original obfuscated name: §_-CA§
package
{
   import gamemodes.*;
   import events.*;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.media.Sound;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1573")]
   public class GameModeSelectPanel extends MovieClip
   {
      
      public var modePanelLabelText:TextField;
      
      public var closeButton:MenuButton;
      
      public var modeIconFrame:ItemIconFrame;
      
      public var modeLongDescriptionText:TextField;
      
      public var modeSubtitleText:TextField;
      
      public var startModeButton:SimpleButton;
      
      public var startButtonLabel:TextField;
      
      public var closeWindowButton:SimpleButton;
      
      public var titleText:TextField;
      
      public var resetItemsTick:MovieClip;
      
      public var modeShortDescription2Text:TextField;
      
      public var startingMoneyInput:TextField;
      
      public var resetItemsToggleButton:MenuButton;
      
      public var modeShortDescription1Text:TextField;
      
      private var itemScrollList:ScrollList;
      
      private var selectedItemClass:Class;
      
      private var resetItemsEnabled:Boolean = true;
      
      public function GameModeSelectPanel()
      {
         super();
         this.clearModeTexts();
         this.buildModeList();
         this.startButtonLabel.mouseEnabled = false;
         this.modePanelLabelText.mouseEnabled = false;
         this.startModeButton.addEventListener(MouseEvent.CLICK,this.onStartModeClicked);
         this.closeWindowButton.addEventListener(MouseEvent.CLICK,this.onQuitModeSelectClicked);
         this.closeButton.addEventListener(MouseEvent.CLICK,this.onQuitModeSelectClicked);
         this.resetItemsToggleButton.addEventListener(MouseEvent.CLICK,this.onResetItemsToggled);
         this.startingMoneyInput.restrict = "0-9";
      }
      
      private function clearModeTexts() : *
      {
         this.titleText.text = "";
         this.modeSubtitleText.text = "";
         this.modeLongDescriptionText.text = "";
         this.modeShortDescription1Text.text = "";
         this.modeShortDescription2Text.text = "";
         this.startingMoneyInput.text = "300";
      }
      
      private function buildModeList() : *
      {
         var _loc2_:GameModeListItem = null;
         this.itemScrollList = new ScrollList(ScrollbarThumbClip,ScrollbarGrabber1,148,262,4);
         addChild(this.itemScrollList);
         this.itemScrollList.x = 15;
         this.itemScrollList.y = 45;
         var _loc1_:* = 0;
         while(_loc1_ < GameControllerList.list.length)
         {
            _loc2_ = new GameModeListItem();
            _loc2_.buttonMode = true;
            _loc2_.arrayID = _loc1_;
            _loc2_.addEventListener(MouseEvent.CLICK,this.listItemClicked);
            _loc2_.doubleClickEnabled = true;
            _loc2_.addEventListener(MouseEvent.ROLL_OUT,this.listItemRoll);
            _loc2_.addEventListener(MouseEvent.ROLL_OVER,this.listItemRoll);
            _loc2_.toptext.mouseEnabled = false;
            _loc2_.toptext.text = GameControllerList.list[_loc1_].$title1;
            _loc2_.subTextField.mouseEnabled = false;
            _loc2_.subTextField.text = GameControllerList.list[_loc1_].$title2;
            _loc2_.mouseChildren = false;
            _loc2_.brightborder.visible = false;
            _loc2_.innerglow.visible = false;
            this.itemScrollList.addItem(_loc2_);
            _loc1_++;
         }
      }
      
      private function listItemRoll(param1:MouseEvent) : *
      {
         if(param1.type == MouseEvent.ROLL_OVER)
         {
            param1.target.innerglow.visible = true;
         }
         else if(param1.type == MouseEvent.ROLL_OUT)
         {
            param1.target.innerglow.visible = false;
         }
      }
      
      private function listItemClicked(param1:MouseEvent) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:Sound = null;
         _loc2_ = Number(param1.target.arrayID);
         this.showModeDetails(GameControllerList.list[_loc2_]);
         this.selectedItemClass = GameControllerList.list[param1.target.arrayID];
         this.clearItemHighlight();
         param1.target.brightborder.visible = true;
         if(!SoundManager.isMuted)
         {
            _loc3_ = new click1();
            _loc3_.play();
         }
      }
      
      private function showModeDetails(param1:Class) : *
      {
         this.titleText.text = param1.$title1;
         this.modeSubtitleText.text = param1.$title2;
         this.modeLongDescriptionText.text = param1.$longDescription;
         this.modeShortDescription1Text.text = param1.$shortDescription1;
         this.modeShortDescription2Text.text = param1.$shortDescription2;
         if(param1.$active)
         {
            this.startButtonLabel.text = "Start";
         }
         else
         {
            this.startButtonLabel.text = "Coming soon";
         }
      }
      
      private function clearItemHighlight() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.itemScrollList.listItems.length)
         {
            this.itemScrollList.listItems[_loc1_].brightborder.visible = false;
            _loc1_++;
         }
      }
      
      private function onStartModeClicked(param1:MouseEvent) : *
      {
         if(Boolean(this.selectedItemClass) && Boolean(this.selectedItemClass.$active))
         {
            dispatchEvent(new ModeSelectedEvent(ModeSelectedEvent.MODE_SELECTED,this.selectedItemClass,this.resetItemsEnabled,Number(this.startingMoneyInput.text)));
         }
      }
      
      private function onQuitModeSelectClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("quitClicked"));
      }
      
      private function onResetItemsToggled(param1:MouseEvent) : *
      {
         this.resetItemsEnabled = !this.resetItemsEnabled;
         this.resetItemsTick.visible = this.resetItemsEnabled;
      }
      
      public function destroy() : *
      {
         this.itemScrollList.destroy();
         this.itemScrollList = null;
         this.selectedItemClass = null;
         this.startModeButton.removeEventListener(MouseEvent.CLICK,this.onStartModeClicked);
         this.closeWindowButton.removeEventListener(MouseEvent.CLICK,this.onQuitModeSelectClicked);
         this.closeButton.removeEventListener(MouseEvent.CLICK,this.onQuitModeSelectClicked);
      }
   }
}

