// Readable reference copy - original obfuscated name: ui.§_-nB§
package ui
{
   import mainmenu.CloseButton;
   import dialogs.OptionButton;
   import events.CheckboxEvent;
   import events.ValueChangedEvent;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.media.SoundMixer;
   import flash.media.SoundTransform;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol928")]
   public class OptionsWindow extends MovieClip
   {
      
      public var optionsScrollMask:MovieClip;
      
      public var scrollbar:SimpleButton;
      
      public var optionsCloseButton:CloseButton;
      
      public var optionsContent:MovieClip;
      
      private var pendingShowFps:Boolean;
      
      private var pendingParticleLevel:Number;
      
      private var pendingWindParticles:Boolean;
      
      private var pendingGore:Boolean;
      
      private var pendingGlobalVolume:Number;
      
      private var pendingMusicVolume:Number;
      
      private var saveButton:OptionButton;
      
      private var cancelButton:OptionButton;
      
      private var pendingBackgroundAnimation:Boolean;
      
      private var _upKey:*;
      
      private var _downKey:*;
      
      private var _leftKey:*;
      
      private var _rightKey:*;
      
      private var _reloadKey:*;
      
      private var _changeWeaponKey:*;
      
      private var _editKey:*;
      
      private var _shopKey:*;
      
      private var _chatKey:*;
      
      private var _tabKey:*;
      
      private var _selectBlockKey:*;
      
      private var _gridKey:*;
      
      private var _lightingKey:*;
      
      private var _saveKey:*;
      
      private var scrollDragOffsetY:Number;
      
      private var rebindingKeyButtonName:String;
      
      public function OptionsWindow()
      {
         super();
         this.optionsCloseButton.addEventListener(MouseEvent.CLICK,this.closeClicked);
         this.optionsContent.fpscheckbox.addEventListener(CheckboxEvent.CHANGED,this.onShowFpsChanged);
         this.optionsContent.backgroundparticlescheckbox.addEventListener(CheckboxEvent.CHANGED,this.onWindParticlesChanged);
         this.optionsContent.gorecheckbox.addEventListener(CheckboxEvent.CHANGED,this.onGoreChanged);
         this.optionsContent.particlelevelbutton.addEventListener(MouseEvent.CLICK,this.onParticleLevelClicked);
         this.optionsContent.panningbackgroundcheckbox.addEventListener(CheckboxEvent.CHANGED,this.onBackgroundAnimationChanged);
         this.pendingShowFps = Settings.showFps;
         this.pendingParticleLevel = Settings.particleDetailLevel;
         this.pendingWindParticles = Settings.windParticlesEnabled;
         this.pendingGore = Settings.goreEnabled;
         this.pendingGlobalVolume = Settings.masterVolume;
         this.pendingMusicVolume = Settings.ambientMusicLevel;
         this.pendingBackgroundAnimation = Settings.$backgroundAnimation;
         this._upKey = Settings.$upKey;
         this._downKey = Settings.$downKey;
         this._leftKey = Settings.$leftKey;
         this._rightKey = Settings.$rightKey;
         this._reloadKey = Settings.$reloadKey;
         this._changeWeaponKey = Settings.$changeWeaponKey;
         this._editKey = Settings.$editKey;
         this._shopKey = Settings.$shopKey;
         this._chatKey = Settings.$chatKey;
         this._tabKey = Settings.$tabKey;
         this._selectBlockKey = Settings.$selectBlockKey;
         this._gridKey = Settings.$gridKey;
         this._lightingKey = Settings.$lightingKey;
         this._saveKey = Settings.$saveKey;
         this.refreshKeyBindingTexts();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.optionsContent.upkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.downkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.leftkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.rightkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.reloadkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.changeweaponkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.editkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.shopkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.chatkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.scoreboardkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.selectblockkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.gridkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.lightingkeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.savekeybutton.addEventListener(MouseEvent.CLICK,this.onKeyBindingButtonClicked);
         this.optionsContent.fpscheckbox.on = this.pendingShowFps;
         this.optionsContent.backgroundparticlescheckbox.on = this.pendingWindParticles;
         this.optionsContent.gorecheckbox.on = this.pendingGore;
         this.optionsContent.panningbackgroundcheckbox.on = this.pendingBackgroundAnimation;
         this.updateParticleLevelText();
         this.optionsContent.globalvolumeslider.setUp(this.pendingGlobalVolume,0,1);
         this.optionsContent.ambientmusicslider.setUp(this.pendingMusicVolume,0,0.5);
         this.optionsContent.globalvolumeslider.addEventListener(ValueChangedEvent.CHANGED,this.onGlobalVolumeChanged);
         this.optionsContent.ambientmusicslider.addEventListener(ValueChangedEvent.CHANGED,this.onMusicVolumeChanged);
         this.saveButton = new OptionButton("green","Save");
         addChild(this.saveButton);
         this.saveButton.x = 69;
         this.saveButton.y = 152;
         this.cancelButton = new OptionButton("red","Cancel");
         addChild(this.cancelButton);
         this.cancelButton.x = -154;
         this.cancelButton.y = 152;
         this.saveButton.addEventListener(MouseEvent.CLICK,this.onSaveOptionsClicked);
         this.cancelButton.addEventListener(MouseEvent.CLICK,this.closeClicked);
         this.scrollbar.addEventListener(MouseEvent.MOUSE_DOWN,this.onScrollbarMouseDown);
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onRebindKeyUp);
      }
      
      private function onSaveOptionsClicked(param1:MouseEvent) : *
      {
         GunGameMain.musicManager.setMusicVolume(this.pendingMusicVolume);
         Settings.showFps = this.pendingShowFps;
         Settings.particleDetailLevel = this.pendingParticleLevel;
         Settings.windParticlesEnabled = this.pendingWindParticles;
         Settings.goreEnabled = this.pendingGore;
         Settings.masterVolume = this.pendingGlobalVolume;
         Settings.ambientMusicLevel = this.pendingMusicVolume;
         Settings.$backgroundAnimation = this.pendingBackgroundAnimation;
         Settings.$upKey = this._upKey;
         Settings.$downKey = this._downKey;
         Settings.$leftKey = this._leftKey;
         Settings.$rightKey = this._rightKey;
         Settings.$reloadKey = this._reloadKey;
         Settings.$changeWeaponKey = this._changeWeaponKey;
         Settings.$editKey = this._editKey;
         Settings.$shopKey = this._shopKey;
         Settings.$chatKey = this._chatKey;
         Settings.$tabKey = this._tabKey;
         Settings.$selectBlockKey = this._selectBlockKey;
         Settings.$gridKey = this._gridKey;
         Settings.$lightingKey = this._lightingKey;
         Settings.$saveKey = this._saveKey;
         Settings.saveSettings();
         SoundMixer.soundTransform = new SoundTransform(this.pendingGlobalVolume);
         dispatchEvent(new Event("closeClicked"));
      }
      
      private function closeClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("closeClicked"));
      }
      
      private function onShowFpsChanged(param1:CheckboxEvent) : *
      {
         this.pendingShowFps = param1.on;
      }
      
      private function onWindParticlesChanged(param1:CheckboxEvent) : *
      {
         this.pendingWindParticles = param1.on;
      }
      
      private function onGoreChanged(param1:CheckboxEvent) : *
      {
         this.pendingGore = param1.on;
      }
      
      private function onBackgroundAnimationChanged(param1:CheckboxEvent) : *
      {
         this.pendingBackgroundAnimation = param1.on;
      }
      
      private function onParticleLevelClicked(param1:MouseEvent) : *
      {
         if(++this.pendingParticleLevel == 4)
         {
            this.pendingParticleLevel = 0;
         }
         this.updateParticleLevelText();
         SoundManager.playSound(SoundButtonClick);
      }
      
      private function updateParticleLevelText() : *
      {
         switch(this.pendingParticleLevel)
         {
            case 0:
               this.optionsContent.particleleveltext.text = "OFF";
               break;
            case 1:
               this.optionsContent.particleleveltext.text = "LOW";
               break;
            case 2:
               this.optionsContent.particleleveltext.text = "MED";
               break;
            case 3:
               this.optionsContent.particleleveltext.text = "HIGH";
         }
      }
      
      private function onGlobalVolumeChanged(param1:ValueChangedEvent) : *
      {
         this.pendingGlobalVolume = param1.newValue;
      }
      
      private function onMusicVolumeChanged(param1:ValueChangedEvent) : *
      {
         this.pendingMusicVolume = param1.newValue;
      }
      
      private function onScrollbarMouseDown(param1:MouseEvent) : *
      {
         stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.addEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
         this.scrollDragOffsetY = param1.localY;
      }
      
      private function onScrollbarDrag(param1:MouseEvent) : *
      {
         this.scrollbar.y = this.mouseY - this.scrollDragOffsetY;
         var _loc3_:* = 136 - this.scrollbar.height;
         this.scrollbar.y = Math.max(this.scrollbar.y,-141);
         this.scrollbar.y = Math.min(this.scrollbar.y,_loc3_);
         var _loc4_:* = (this.scrollbar.y - -141) / (_loc3_ - -141);
         this.optionsContent.y = -128 - Math.max(this.optionsContent.height + 50 - this.optionsScrollMask.height,0) * _loc4_;
      }
      
      private function onScrollbarMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
      }
      
      private function refreshKeyBindingTexts() : *
      {
         this.optionsContent.upkeytext.text = ChazTools.keyStringFromKeyCode(this._upKey);
         this.optionsContent.downkeytext.text = ChazTools.keyStringFromKeyCode(this._downKey);
         this.optionsContent.leftkeytext.text = ChazTools.keyStringFromKeyCode(this._leftKey);
         this.optionsContent.rightkeytext.text = ChazTools.keyStringFromKeyCode(this._rightKey);
         this.optionsContent.reloadkeytext.text = ChazTools.keyStringFromKeyCode(this._reloadKey);
         this.optionsContent.changeweaponkeytext.text = ChazTools.keyStringFromKeyCode(this._changeWeaponKey);
         this.optionsContent.editkeytext.text = ChazTools.keyStringFromKeyCode(this._editKey);
         this.optionsContent.shopkeytext.text = ChazTools.keyStringFromKeyCode(this._shopKey);
         this.optionsContent.chatkeytext.text = ChazTools.keyStringFromKeyCode(this._chatKey);
         this.optionsContent.scoreboardkeytext.text = ChazTools.keyStringFromKeyCode(this._tabKey);
         this.optionsContent.selectblockkeytext.text = ChazTools.keyStringFromKeyCode(this._selectBlockKey);
         this.optionsContent.gridkeytext.text = ChazTools.keyStringFromKeyCode(this._gridKey);
         this.optionsContent.lightingkeytext.text = ChazTools.keyStringFromKeyCode(this._lightingKey);
         this.optionsContent.savekeytext.text = ChazTools.keyStringFromKeyCode(this._saveKey);
      }
      
      private function onKeyBindingButtonClicked(param1:MouseEvent) : *
      {
         this.refreshKeyBindingTexts();
         this.rebindingKeyButtonName = param1.target.name;
         switch(this.rebindingKeyButtonName)
         {
            case "upkeybutton":
               this.optionsContent.upkeytext.text = "???";
               break;
            case "downkeybutton":
               this.optionsContent.downkeytext.text = "???";
               break;
            case "leftkeybutton":
               this.optionsContent.leftkeytext.text = "???";
               break;
            case "rightkeybutton":
               this.optionsContent.rightkeytext.text = "???";
               break;
            case "reloadkeybutton":
               this.optionsContent.reloadkeytext.text = "???";
               break;
            case "changeweaponkeybutton":
               this.optionsContent.changeweaponkeytext.text = "???";
               break;
            case "editkeybutton":
               this.optionsContent.editkeytext.text = "???";
               break;
            case "shopkeybutton":
               this.optionsContent.shopkeytext.text = "???";
               break;
            case "chatkeybutton":
               this.optionsContent.chatkeytext.text = "???";
               break;
            case "scoreboardkeybutton":
               this.optionsContent.scoreboardkeytext.text = "???";
               break;
            case "selectblockkeybutton":
               this.optionsContent.selectblockkeytext.text = "???";
               break;
            case "gridkeybutton":
               this.optionsContent.gridkeytext.text = "???";
               break;
            case "lightingkeybutton":
               this.optionsContent.lightingkeytext.text = "???";
               break;
            case "savekeybutton":
               this.optionsContent.savekeytext.text = "???";
         }
      }
      
      private function onRebindKeyUp(param1:KeyboardEvent) : *
      {
         if(param1.keyCode != 27)
         {
            switch(this.rebindingKeyButtonName)
            {
               case "upkeybutton":
                  this._upKey = param1.keyCode;
                  break;
               case "downkeybutton":
                  this._downKey = param1.keyCode;
                  break;
               case "leftkeybutton":
                  this._leftKey = param1.keyCode;
                  break;
               case "rightkeybutton":
                  this._rightKey = param1.keyCode;
                  break;
               case "reloadkeybutton":
                  this._reloadKey = param1.keyCode;
                  break;
               case "changeweaponkeybutton":
                  this._changeWeaponKey = param1.keyCode;
                  break;
               case "editkeybutton":
                  this._editKey = param1.keyCode;
                  break;
               case "shopkeybutton":
                  this._shopKey = param1.keyCode;
                  break;
               case "chatkeybutton":
                  this._chatKey = param1.keyCode;
                  break;
               case "scoreboardkeybutton":
                  this._tabKey = param1.keyCode;
                  break;
               case "selectblockkeybutton":
                  this._selectBlockKey = param1.keyCode;
                  break;
               case "gridkeybutton":
                  this._gridKey = param1.keyCode;
                  break;
               case "lightingkeybutton":
                  this._lightingKey = param1.keyCode;
                  break;
               case "savekeybutton":
                  this._saveKey = param1.keyCode;
            }
         }
         this.rebindingKeyButtonName = "";
         this.refreshKeyBindingTexts();
      }
      
      public function destroy() : *
      {
         this.optionsCloseButton.removeEventListener(MouseEvent.CLICK,this.closeClicked);
         this.optionsContent.fpscheckbox.removeEventListener(CheckboxEvent.CHANGED,this.onShowFpsChanged);
         this.optionsContent.backgroundparticlescheckbox.removeEventListener(CheckboxEvent.CHANGED,this.onWindParticlesChanged);
         this.optionsContent.gorecheckbox.removeEventListener(CheckboxEvent.CHANGED,this.onGoreChanged);
         this.optionsContent.particlelevelbutton.removeEventListener(MouseEvent.CLICK,this.onParticleLevelClicked);
         this.optionsContent.globalvolumeslider.removeEventListener(ValueChangedEvent.CHANGED,this.onGlobalVolumeChanged);
         this.optionsContent.ambientmusicslider.removeEventListener(ValueChangedEvent.CHANGED,this.onMusicVolumeChanged);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onRebindKeyUp);
      }
   }
}

