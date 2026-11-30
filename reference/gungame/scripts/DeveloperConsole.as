// Readable reference copy - original obfuscated name: §_-8l§
package
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.TextEvent;
   import flash.net.SharedObject;
   import flash.text.*;
   import flash.utils.describeType;
   import flash.utils.getDefinitionByName;
   import flash.utils.getTimer;
   
   public class DeveloperConsole extends Sprite
   {
      
      public var consoleHeight:Number = 145;
      
      public var autoCompleteMaxLines:int = 20;
      
      public var autoCompleteShowTypes:Boolean = true;
      
      public var allowTempVariables:Boolean = true;
      
      public var slideAnimation:Boolean = true;
      
      public var slideSpeed:Number = 15;
      
      public var tracerView:Boolean = true;
      
      public var tracerActualTrace:Boolean = false;
      
      public var tracerActualTraceFPS:Boolean = false;
      
      public var tracerActualTraceLayout:String = "name : value";
      
      public var tracerOneCiclePerLine:Boolean = true;
      
      public var tracerOneCiclePerLine_seperator:String = "   ";
      
      private const TYPE_COLOR:String = "06C1FF";
      
      private const PARAM_TYPE_COLOR:String = "B5B5B5";
      
      private const CONSOLE_TITLE:String = "Torrunt\'s AS3 Developer Console";
      
      private const HELP_TEXT:String = " - Type \'clear\' to clear the console\n" + " - Type \'author\' to get info on the author of this console\n" + " - Use Quotations when you want enter string literal with spaces (\"\")\n" + " - Use Square Brackets when you want to use an arral literal (e.g:[0][1])\n" + " - You can do multiple commands at once by seperating them with \';\'s\n" + " - You can also put x# after a \';\' to do that command # many times\n" + " - Calculations are allowed when assigning or in parameters (+,-,*,/,%). BIMDAS is not supported\n" + " - Type \'trace:something\' to start tracing something or \'stoptrace:something\' to stop tracing it\n" + " - You can also use \'trace:fps\' to check your fps\n" + " - Toggle Fullscreen console with the F7 key\n" + " - Use the Up/Down arrow keys to go through your previous used commands or suggestions\n" + " - Use PAGE UP/DOWN and HOME/END on your keyboard to scroll up and down";
      
      private const AUTHOR_TEXT:String = this.CONSOLE_TITLE + " was programmed by Corey Zeke Womack (Torrunt)\nme@torrunt.net\nhttp://torrunt.net";
      
      private var main:*;
      
      private var consoleIsOpen:Boolean = false;
      
      private var container:Sprite = new Sprite();
      
      private var autoCompleteField:TextField;
      
      private var consoleTextFormat:TextFormat;
      
      private var outputField:TextField;
      
      private var inputField:TextField;
      
      private var autoCompleteEntries:Array = new Array();
      
      private var commandHistory:Array = new Array();
      
      private var browseList:Array;
      
      private var browseIndex:int = -1;
      
      private const consoleHeight_default:Number = this.consoleHeight;
      
      private var tempVarNames:Array = new Array();
      
      private var tempVarValues:Array = new Array();
      
      private var isAnimating:Boolean = false;
      
      private var animationTarget:Number = 0;
      
      private var tracer:TextField;
      
      private var tracerNames:TextField;
      
      private var traceVars:Array = new Array();
      
      private var tracerAlignX:Number;
      
      private var tracerAlignY:Number;
      
      public var fps:String;
      
      private var fpsLastTime:uint = getTimer();
      
      private var fpsFrameCount:uint = 0;
      
      private var activated:Boolean = false;
      
      private var moveCaretToEndOnKeyUp:Boolean = false;
      
      private var hasAutoCompleteResults:Boolean = false;
      
      private var autoCompleteTruncated:Boolean = false;
      
      public function DeveloperConsole(param1:*)
      {
         super();
         this.main = param1;
         addChild(this.container);
         this.consoleTextFormat = new TextFormat();
         this.consoleTextFormat.size = 14;
         this.consoleTextFormat.font = "Courier New";
         this.consoleTextFormat.color = 16777215;
         this.outputField = new TextField();
         this.container.addChild(this.outputField);
         this.outputField.width = this.main.stage.stageWidth;
         this.outputField.height = this.consoleHeight - 20;
         this.outputField.alpha = 0.85;
         this.outputField.selectable = true;
         this.outputField.multiline = true;
         this.outputField.wordWrap = true;
         this.outputField.defaultTextFormat = this.consoleTextFormat;
         this.outputField.background = true;
         this.outputField.backgroundColor = 0;
         this.inputField = new TextField();
         this.inputField.type = TextFieldType.INPUT;
         this.container.addChild(this.inputField);
         this.inputField.width = this.main.stage.stageWidth;
         this.inputField.height = 21;
         this.inputField.y = this.outputField.height;
         this.inputField.x = 0;
         this.inputField.alpha = 0.85;
         this.inputField.defaultTextFormat = this.consoleTextFormat;
         this.inputField.background = true;
         this.inputField.backgroundColor = 4934475;
         this.autoCompleteField = new TextField();
         this.container.addChild(this.autoCompleteField);
         this.autoCompleteField.width = 150;
         this.autoCompleteField.height = 20;
         this.autoCompleteField.y = this.inputField.y + this.inputField.height;
         this.autoCompleteField.alpha = 0.85;
         this.autoCompleteField.selectable = false;
         this.autoCompleteField.defaultTextFormat = this.consoleTextFormat;
         this.autoCompleteField.background = true;
         this.autoCompleteField.backgroundColor = 0;
         this.autoCompleteField.autoSize = TextFieldAutoSize.LEFT;
         this.autoCompleteField.visible = false;
         this.autoCompleteField.multiline = true;
         this.tracerAlignX = this.main.stage.stageWidth - 5;
         this.tracerAlignY = 5;
         this.consoleTextFormat.bold = true;
         this.tracer = new TextField();
         addChild(this.tracer);
         this.tracer.alpha = 0.75;
         this.tracer.selectable = false;
         this.consoleTextFormat.align = "right";
         this.tracer.defaultTextFormat = this.consoleTextFormat;
         this.tracer.background = true;
         this.tracer.backgroundColor = 6710886;
         this.tracer.autoSize = TextFieldAutoSize.LEFT;
         this.tracer.visible = false;
         this.tracerNames = new TextField();
         addChild(this.tracerNames);
         this.tracerNames.alpha = 0.75;
         this.tracerNames.selectable = false;
         this.consoleTextFormat.align = "left";
         this.tracerNames.defaultTextFormat = this.consoleTextFormat;
         this.tracerNames.background = true;
         this.tracerNames.backgroundColor = 6710886;
         this.tracerNames.autoSize = TextFieldAutoSize.LEFT;
         this.tracerNames.visible = false;
         this.echo(this.CONSOLE_TITLE,"-","torrunt.net");
         if(this.slideAnimation)
         {
            this.container.y = -this.outputField.height - this.inputField.height;
         }
         this.container.visible = false;
         var _loc2_:SharedObject = SharedObject.getLocal("gungame/developerconsole","/");
         if(_loc2_.data.activated)
         {
            this.activated = true;
         }
      }
      
      public function open() : void
      {
         if(this.consoleIsOpen)
         {
            return;
         }
         this.container.visible = true;
         this.consoleIsOpen = true;
         this.main.stage.focus = this.inputField;
         this.main.stage.addEventListener(KeyboardEvent.KEY_UP,this.onConsoleKeyUp);
         this.main.stage.addEventListener(KeyboardEvent.KEY_DOWN,this.onConsoleKeyDown);
         this.inputField.addEventListener(TextEvent.TEXT_INPUT,this.onConsoleTextInput);
         if(this.slideAnimation)
         {
            this.startSlideAnimation(true);
         }
      }
      
      public function close() : void
      {
         if(!this.consoleIsOpen)
         {
            return;
         }
         this.container.visible = false;
         this.consoleIsOpen = false;
         this.inputField.text = "";
         this.browseIndex = -1;
         this.main.stage.removeEventListener(KeyboardEvent.KEY_UP,this.onConsoleKeyUp);
         this.main.stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.onConsoleKeyDown);
         this.inputField.removeEventListener(TextEvent.TEXT_INPUT,this.onConsoleTextInput);
         if(this.slideAnimation)
         {
            this.startSlideAnimation(false);
         }
      }
      
      public function toggle() : void
      {
         if(this.consoleIsOpen)
         {
            this.close();
         }
         else
         {
            this.open();
         }
      }
      
      public function isOpen() : Boolean
      {
         return this.consoleIsOpen;
      }
      
      private function onConsoleKeyDown(param1:KeyboardEvent) : void
      {
         if(param1.keyCode == 13 && this.inputField.text != "")
         {
            this.echo(this.inputField.text,"#999999");
            if(this.commandHistory[this.commandHistory.length - 1] != this.inputField.text)
            {
               this.commandHistory.push(this.inputField.text);
               this.browseIndex = -1;
            }
            this.runCommand(this.inputField.text);
            this.inputField.text = "";
            this.clearAutoComplete();
         }
         if(param1.keyCode == 8)
         {
            if(this.inputField.length - 1 <= 0)
            {
               this.clearAutoComplete();
            }
            else
            {
               this.updateAutoComplete(this.inputField.text.substr(0,this.inputField.length - 1));
            }
         }
         if(this.autoCompleteField.visible)
         {
            this.browseList = this.autoCompleteEntries;
         }
         else
         {
            this.browseList = this.commandHistory;
         }
         if(param1.keyCode == 38 && this.browseList[this.browseList.length - 1 - (this.browseIndex + 1)] != null)
         {
            ++this.browseIndex;
            this.changeInputbox();
            this.moveCaretToEndOnKeyUp = true;
         }
         if(param1.keyCode == 40)
         {
            if(this.browseList[this.browseList.length - 1 - (this.browseIndex - 1)] != null)
            {
               --this.browseIndex;
               this.changeInputbox();
            }
            else if(this.browseList == this.commandHistory)
            {
               this.inputField.text = "";
               this.browseIndex = -1;
            }
         }
         if(param1.keyCode == 33)
         {
            --this.outputField.scrollV;
         }
         if(param1.keyCode == 34)
         {
            ++this.outputField.scrollV;
         }
         if(param1.keyCode == 36)
         {
            this.outputField.scrollV = 0;
         }
         if(param1.keyCode == 35)
         {
            this.outputField.scrollV = this.outputField.maxScrollV;
         }
         if(param1.keyCode == 118)
         {
            this.toggleFullscreenConsole();
         }
      }
      
      private function onConsoleKeyUp(param1:KeyboardEvent) : void
      {
         if(this.moveCaretToEndOnKeyUp)
         {
            this.inputField.setSelection(this.inputField.length,this.inputField.length);
            this.moveCaretToEndOnKeyUp = false;
         }
      }
      
      private function changeInputbox() : void
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(this.browseList == this.autoCompleteEntries)
         {
            if(this.inputField.text.lastIndexOf("();") + 3 == this.inputField.length)
            {
               this.inputField.text = this.inputField.text.substr(0,this.inputField.length - 3);
            }
            _loc1_ = this.lastIndexesOf(_loc1_,this.inputField.text,["."," ","(",",","-","+","/","*","%",";",":","["]);
            _loc2_ = int(_loc1_[0]);
            _loc3_ = 1;
            while(_loc3_ < _loc1_.length)
            {
               if(_loc1_[_loc3_] > _loc2_)
               {
                  _loc2_ = int(_loc1_[_loc3_]);
               }
               _loc3_++;
            }
            if(this.inputField.text.charAt(_loc2_) == "(" && _loc2_ == this.inputField.length - 1)
            {
               this.inputField.text = this.inputField.text.substr(0,_loc2_);
               this.changeInputbox();
               return;
            }
            this.inputField.text = this.inputField.text.substr(0,_loc2_ + 1);
            this.inputField.appendText(this.browseList[this.browseList.length - 1 - this.browseIndex]);
         }
         else
         {
            this.inputField.text = this.browseList[this.browseList.length - 1 - this.browseIndex];
         }
         this.inputField.setSelection(this.inputField.length,this.inputField.length);
      }
      
      private function onConsoleTextInput(param1:TextEvent) : void
      {
         if(param1.text == "`" || this.inputField.text == "`")
         {
            this.inputField.text = this.inputField.text.slice(0,-1);
         }
         this.updateAutoComplete(this.inputField.text + param1.text);
      }
      
      private function updateAutoComplete(param1:String) : void
      {
         var _loc2_:Array = null;
         var _loc5_:* = undefined;
         var _loc6_:String = null;
         var _loc7_:XML = null;
         var _loc8_:String = null;
         var _loc9_:XML = null;
         var _loc10_:XML = null;
         var _loc11_:XML = null;
         var _loc12_:String = null;
         var _loc13_:Boolean = false;
         var _loc14_:XML = null;
         this.clearAutoComplete();
         this.hasAutoCompleteResults = false;
         this.autoCompleteTruncated = false;
         if(param1.length == 0)
         {
            return;
         }
         if(param1.indexOf(";") > 1)
         {
            param1 = param1.slice(param1.lastIndexOf(";") + 1,param1.length);
         }
         param1 = this.stringReplaceAll(param1," ");
         _loc2_ = this.lastIndexesOf(_loc2_,param1,["(","=",",","-","+","/","*","%",":","["]);
         if(this.countChar(param1,"]") == this.countChar(param1,"["))
         {
            _loc2_.pop();
         }
         if(this.countChar(param1,")") == this.countChar(param1,"("))
         {
            _loc2_.shift();
         }
         var _loc3_:int = int(_loc2_[0]);
         var _loc4_:int = 1;
         while(_loc4_ < _loc2_.length)
         {
            if(_loc2_[_loc4_] > _loc3_)
            {
               _loc3_ = int(_loc2_[_loc4_]);
            }
            _loc4_++;
         }
         param1 = param1.substring(_loc3_ + 1,param1.length);
         if(param1 != "")
         {
            try
            {
               _loc5_ = this.stringToVarWithCalculation(param1,this.main,true);
               _loc6_ = param1.substring(param1.lastIndexOf(".") + 1,param1.length);
               _loc7_ = describeType(_loc5_);
               _loc8_ = "";
               if(_loc7_.*.length() > 3)
               {
                  for each(_loc9_ in _loc7_.variable)
                  {
                     if(this.autoCompleteField.numLines >= this.autoCompleteMaxLines)
                     {
                        this.autoCompleteTruncated = true;
                        break;
                     }
                     if(_loc9_.@name.indexOf(_loc6_) == 0)
                     {
                        if(this.autoCompleteShowTypes)
                        {
                           _loc8_ = ":" + "<font color=\"#" + this.TYPE_COLOR + "\">" + _loc9_.@type + "</font>";
                        }
                        this.autoCompleteEntries.push(_loc9_.@name);
                        this.autoCompleteField.htmlText += _loc9_.@name + _loc8_ + "<br>";
                        this.hasAutoCompleteResults = true;
                     }
                  }
                  for each(_loc10_ in _loc7_.accessor)
                  {
                     if(this.autoCompleteField.numLines >= this.autoCompleteMaxLines)
                     {
                        this.autoCompleteTruncated = true;
                        break;
                     }
                     if(_loc10_.@name.indexOf(_loc6_) == 0)
                     {
                        if(this.autoCompleteShowTypes)
                        {
                           _loc8_ = ":" + "<font color=\"#" + this.TYPE_COLOR + "\">" + _loc10_.@type + "</font>";
                        }
                        this.autoCompleteEntries.push(_loc10_.@name);
                        this.autoCompleteField.htmlText += _loc10_.@name + _loc8_ + " <font color=\"#818181\">(accessor)</font><br>";
                        this.hasAutoCompleteResults = true;
                     }
                  }
                  for each(_loc11_ in _loc7_.method)
                  {
                     if(this.autoCompleteField.numLines >= this.autoCompleteMaxLines)
                     {
                        this.autoCompleteTruncated = true;
                        break;
                     }
                     if(_loc11_.@name.indexOf(_loc6_) == 0)
                     {
                        if(this.autoCompleteShowTypes)
                        {
                           _loc8_ = ":" + "<font color=\"#" + this.TYPE_COLOR + "\">" + _loc11_.@returnType + "</font>";
                        }
                        _loc12_ = _loc11_.@name + "(";
                        this.hasAutoCompleteResults = true;
                        if(_loc11_.parameter != undefined)
                        {
                           _loc13_ = true;
                           for each(_loc14_ in _loc11_.parameter)
                           {
                              if(!_loc13_)
                              {
                                 _loc12_ += ", ";
                              }
                              else
                              {
                                 _loc13_ = false;
                              }
                              _loc12_ += "<font color=\"#" + this.PARAM_TYPE_COLOR + "\">" + _loc14_.@type + "</font>";
                           }
                           this.autoCompleteEntries.push(_loc11_.@name + "(");
                        }
                        else
                        {
                           this.autoCompleteEntries.push(_loc11_.@name + "();");
                        }
                        this.autoCompleteField.htmlText += _loc12_ + ")" + _loc8_ + "<br>";
                     }
                  }
               }
               if(this.hasAutoCompleteResults)
               {
                  if(this.autoCompleteTruncated)
                  {
                     this.autoCompleteField.htmlText += "...";
                  }
                  if(this.consoleHeight == this.main.stage.stageHeight)
                  {
                     this.autoCompleteField.y = this.inputField.y - this.autoCompleteField.height;
                  }
                  else
                  {
                     this.autoCompleteField.y = this.inputField.y + this.inputField.height;
                  }
                  this.autoCompleteField.visible = true;
                  this.browseIndex = this.autoCompleteEntries.length;
               }
            }
            catch(er:Error)
            {
            }
         }
      }
      
      private function clearAutoComplete() : void
      {
         this.autoCompleteField.visible = false;
         this.autoCompleteField.htmlText = "";
         this.autoCompleteField.height = 20;
         this.autoCompleteEntries = new Array();
         this.browseIndex = -1;
      }
      
      public function runCommand(param1:String) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:SharedObject = null;
         if(this.activated)
         {
            if(param1.indexOf(";") > 1)
            {
               _loc2_ = param1.split(";");
               _loc3_ = 0;
               while(_loc3_ < _loc2_.length)
               {
                  if(_loc2_[_loc3_].indexOf("x") == 0)
                  {
                     _loc2_[_loc3_] = Number(_loc2_[_loc3_].slice(1,_loc2_[_loc3_].length));
                     _loc4_ = 1;
                     while(_loc4_ < _loc2_[_loc3_])
                     {
                        this.executeCommand(_loc2_[_loc3_ - 1]);
                        _loc4_++;
                     }
                  }
                  else if(_loc2_[_loc3_] != "")
                  {
                     this.executeCommand(_loc2_[_loc3_]);
                  }
                  _loc3_++;
               }
            }
            else
            {
               this.executeCommand(param1);
            }
         }
         else if(param1 == "fuck")
         {
            this.activated = true;
            this.echo("Console activated.");
            _loc5_ = SharedObject.getLocal("gungame/developerconsole","/");
            _loc5_.data.activated = true;
            _loc5_.flush();
         }
         else
         {
            this.echoInfo("Console must be activated first!");
         }
      }
      
      private function executeCommand(param1:String) : void
      {
         var _loc2_:Array = null;
         param1 = this.stringReplaceAll(param1,";");
         param1 = this.stringReplaceButExclude(param1," ",["\""],"",[false]);
         if(param1.indexOf("=") > 0)
         {
            _loc2_ = param1.split("=");
            _loc2_ = this.normalizeCompoundAssignment(_loc2_);
            _loc2_[1] = this.stringToVarWithCalculation(_loc2_[1]);
            this.changeVar(_loc2_[0],_loc2_[1]);
         }
         else if(param1.indexOf("trace:") == 0)
         {
            this.startTrace(param1);
         }
         else if(param1.indexOf("stoptrace:") == 0)
         {
            this.stopTrace(param1);
         }
         else
         {
            switch(param1)
            {
               case "clear":
                  this.outputField.text = "";
                  break;
               case "help":
                  this.echo(this.HELP_TEXT,"#0099CC");
                  break;
               case "author":
                  this.echo(this.AUTHOR_TEXT,"#0099CC");
                  break;
               default:
                  this.evaluateAndPrint(param1);
            }
         }
      }
      
      private function evaluateAndPrint(param1:String) : void
      {
         var value:* = undefined;
         var varname:String = param1;
         var rstring:String = varname + " returned ";
         try
         {
            value = this.stringToVarWithCalculation(varname);
            if(value == undefined)
            {
               return;
            }
            rstring += value;
            this.echo(rstring);
         }
         catch(er:Error)
         {
            error(er.message);
         }
      }
      
      private function changeVar(param1:String, param2:*) : void
      {
         var str:String = null;
         var v:Array = null;
         var index:int = 0;
         var varname:String = param1;
         var vset:* = param2;
         try
         {
            try
            {
               if(vset is String)
               {
                  vset = this.stringToArray(vset);
               }
            }
            catch(er:Error)
            {
            }
            if(vset == "true")
            {
               vset = true;
            }
            else if(vset == "false")
            {
               vset = false;
            }
            if(!isNaN(vset))
            {
               vset = Number(vset);
            }
            str = this.stringReplaceButExclude(varname,".",["[","]","(",")"],"`",[false,false,false,false]);
            v = str.split("`");
            if(!this.assignVariable(varname,vset,v,this.main))
            {
               throw new Error();
            }
         }
         catch(er:Error)
         {
            index = tempVarNames.indexOf(v[0]);
            if(index == -1 && stringToVar(varname) != varname)
            {
               error("Invalid type");
            }
            else if(allowTempVariables && v.length == 1)
            {
               tempVarNames.push(v[0]);
               tempVarValues.push(vset);
               echoInfo("Temporary variable called \"" + v[0] + "\" created with the value " + vset);
            }
            else
            {
               error(er.message);
            }
         }
      }
      
      private function assignVariable(param1:String, param2:*, param3:Array, param4:*, param5:Boolean = false) : Boolean
      {
         var tempAry:Array = null;
         var i:int = 0;
         var cl:* = undefined;
         var index:int = 0;
         var varname:String = param1;
         var vset:* = param2;
         var v:Array = param3;
         var ob:* = param4;
         var skipFirstIndex:Boolean = param5;
         try
         {
            i = skipFirstIndex ? 1 : 0;
            for(; i < v.length - 1; i++)
            {
               if(v[i].indexOf("[") <= -1)
               {
                  ob = ob[v[i]];
                  continue;
               }
               tempAry = this.stringToArrayItem(v[i]);
               switch(tempAry.length)
               {
                  case 4:
                     ob = ob[tempAry[0]][tempAry[1]][tempAry[2]][tempAry[3]];
                     break;
                  case 3:
                     ob = ob[tempAry[0]][tempAry[1]][tempAry[2]];
                     break;
                  default:
                     ob = ob[tempAry[0]][tempAry[1]];
               }
            }
            if(v[v.length - 1].indexOf("[") == -1)
            {
               ob[v[v.length - 1]] = vset;
               this.echo(varname + " is now " + ob[v[v.length - 1]]);
            }
            else
            {
               tempAry = this.stringToArrayItem(v[v.length - 1]);
               switch(tempAry.length)
               {
                  case 4:
                     ob[tempAry[0]][tempAry[1]][tempAry[2]][tempAry[3]] = vset;
                     break;
                  case 3:
                     ob[tempAry[0]][tempAry[1]][tempAry[2]] = vset;
                     break;
                  default:
                     ob[tempAry[0]][tempAry[1]] = vset;
               }
            }
            return true;
         }
         catch(e:Error)
         {
            cl = v[0];
            i = 0;
            while(i < v.length)
            {
               try
               {
                  ob = getDefinitionByName(cl) as Class;
                  break;
               }
               catch(e:Error)
               {
                  cl = cl + "." + v[i + 1];
               }
               i++;
            }
            if(ob is Class)
            {
               i++;
               while(i < v.length)
               {
                  ob[v[v.length - 1]] = vset;
                  echo(varname + " is now " + ob[v[v.length - 1]]);
                  i++;
               }
               return v.length > 1;
            }
            index = tempVarNames.indexOf(v[0].indexOf("[") == -1 ? v[0] : v[0].substring(0,v[0].indexOf("[")));
            if(index != -1)
            {
               if(v.length > 1 || v[0].indexOf("[") != -1)
               {
                  ob = tempVarValues[index];
                  i = v[0].indexOf("[") != -1 ? 0 : 1;
                  for(; i < v.length; i++)
                  {
                     if(v[i].indexOf("[") == -1)
                     {
                        ob[v[i]] = vset;
                        echo(varname + " is now " + ob[v[i]]);
                        continue;
                     }
                     tempAry = stringToArrayItem(v[i]);
                     if(i == 0)
                     {
                        tempAry.shift();
                     }
                     switch(tempAry.length)
                     {
                        case 4:
                           ob[tempAry[0]][tempAry[1]][tempAry[2]][tempAry[3]] = vset;
                           break;
                        case 3:
                           ob[tempAry[0]][tempAry[1]][tempAry[2]] = vset;
                           break;
                        case 2:
                           ob[tempAry[0]][tempAry[1]] = vset;
                           break;
                        default:
                           ob[tempAry[0]] = vset;
                     }
                  }
               }
               else
               {
                  tempVarValues[index] = vset;
                  echo(varname + " is now " + tempVarValues[index]);
               }
               return true;
            }
            return false;
         }
      }
      
      private function stringToVar(param1:String, param2:* = null, param3:Boolean = false) : *
      {
         var ob:* = undefined;
         var lo:int = 0;
         var splitString:String = null;
         var v:Array = null;
         var i:int = 0;
         var tempAry:Array = null;
         var cl:* = undefined;
         var index:int = 0;
         var str:String = param1;
         var base:* = param2;
         var leaveOutLast:Boolean = param3;
         if(base == null)
         {
            base = this.main;
         }
         ob = str;
         lo = 0;
         if(leaveOutLast)
         {
            lo = 1;
         }
         if(str.indexOf("\"") == -1 && isNaN(Number(str)))
         {
            splitString = this.stringReplaceButExclude(str,".",["[","]","(",")"],"`",[false,false,false,false]);
            v = splitString.split("`");
            try
            {
               ob = base;
               i = 0;
               for(; i < v.length - lo; i++)
               {
                  if(v[i].indexOf("[") == -1)
                  {
                     ob = ob[v[i]];
                     continue;
                  }
                  tempAry = this.stringToArrayItem(v[i]);
                  switch(tempAry.length)
                  {
                     case 4:
                        ob = ob[tempAry[0]][tempAry[1]][tempAry[2]][tempAry[3]];
                        break;
                     case 3:
                        ob = ob[tempAry[0]][tempAry[1]][tempAry[2]];
                        break;
                     default:
                        ob = ob[tempAry[0]][tempAry[1]];
                  }
               }
               if(ob == undefined)
               {
                  throw new Error();
               }
            }
            catch(e:Error)
            {
               cl = v[0];
               i = 0;
               while(i < v.length)
               {
                  try
                  {
                     ob = getDefinitionByName(cl) as Class;
                     break;
                  }
                  catch(e:Error)
                  {
                     cl = cl + "." + v[i + 1];
                  }
                  i++;
               }
               if(ob is Class)
               {
                  i++;
                  for(; i < v.length - lo; i++)
                  {
                     if(v[i].indexOf("[") == -1)
                     {
                        ob = ob[v[i]];
                        continue;
                     }
                     tempAry = stringToArrayItem(v[i]);
                     switch(tempAry.length)
                     {
                        case 4:
                           ob = ob[tempAry[0]][tempAry[1]][tempAry[2]][tempAry[3]];
                           break;
                        case 3:
                           ob = ob[tempAry[0]][tempAry[1]][tempAry[2]];
                           break;
                        default:
                           ob = ob[tempAry[0]][tempAry[1]];
                     }
                  }
               }
               else
               {
                  index = tempVarNames.indexOf(v[0].indexOf("[") == -1 ? v[0] : v[0].substring(0,v[0].indexOf("[")));
                  if(index != -1)
                  {
                     ob = tempVarValues[index];
                     i = v[0].indexOf("[") != -1 ? 0 : 1;
                     for(; i < v.length; i++)
                     {
                        if(v[i].indexOf("[") == -1)
                        {
                           ob = ob[v[i]];
                           continue;
                        }
                        tempAry = stringToArrayItem(v[i]);
                        if(i == 0)
                        {
                           tempAry.shift();
                        }
                        switch(tempAry.length)
                        {
                           case 4:
                              ob = ob[tempAry[0]][tempAry[1]][tempAry[2]][tempAry[3]];
                              break;
                           case 3:
                              ob = ob[tempAry[0]][tempAry[1]][tempAry[2]];
                              break;
                           case 2:
                              ob = ob[tempAry[0]][tempAry[1]];
                              break;
                           default:
                              ob = ob[tempAry[0]];
                        }
                     }
                  }
                  else
                  {
                     ob = str;
                  }
               }
            }
         }
         return ob;
      }
      
      private function stringToFunc(param1:String, param2:* = null, param3:Boolean = false) : *
      {
         var _loc7_:Array = null;
         var _loc4_:String = param1.substring(param1.indexOf(")") + 2);
         param1 = param1.substring(0,param1.indexOf(")"));
         var _loc5_:String = param1.substring(0,param1.indexOf("("));
         var _loc6_:String = param1.substring(param1.indexOf("(") + 1);
         if(_loc6_ == "")
         {
            _loc7_ = new Array();
         }
         else
         {
            _loc7_ = this.stringToPars(_loc6_);
         }
         if(_loc4_ == "")
         {
            return this.stringToVar(_loc5_,param2,param3).apply(null,_loc7_);
         }
         return this.stringToVarWithCalculation(_loc4_,this.stringToVar(_loc5_).apply(null,_loc7_),param3);
      }
      
      private function stringToNewInstance(param1:String, param2:Boolean = true) : *
      {
         var pars:Array = null;
         var obj:* = undefined;
         var str:String = param1;
         var allowError:Boolean = param2;
         str = str.replace("new","");
         str = this.stringReplaceAll(str,")");
         var cl:* = str;
         var p:String = "";
         if(str.indexOf("(") != -1)
         {
            cl = str.substring(0,str.indexOf("("));
            p = str.substring(str.indexOf("(") + 1);
         }
         if(p == "")
         {
            pars = new Array();
         }
         else
         {
            pars = this.stringToPars(p);
         }
         cl = this.stringToVar(cl);
         try
         {
            switch(pars.length)
            {
               default:
                  obj = new cl();
                  break;
               case 1:
                  obj = new cl(pars[0]);
                  break;
               case 2:
                  obj = new cl(pars[0],pars[1]);
                  break;
               case 3:
                  obj = new cl(pars[0],pars[1],pars[2]);
                  break;
               case 4:
                  obj = new cl(pars[0],pars[1],pars[2],pars[3]);
                  break;
               case 5:
                  obj = new cl(pars[0],pars[1],pars[2],pars[3],pars[4]);
                  break;
               case 6:
                  obj = new cl(pars[0],pars[1],pars[2],pars[3],pars[4],pars[5]);
                  break;
               case 7:
                  obj = new cl(pars[0],pars[1],pars[2],pars[3],pars[4],pars[5],pars[6]);
                  break;
               case 8:
                  obj = new cl(pars[0],pars[1],pars[2],pars[3],pars[4],pars[5],pars[6],pars[7]);
                  break;
               case 9:
                  obj = new cl(pars[0],pars[1],pars[2],pars[3],pars[4],pars[5],pars[6],pars[7],pars[8]);
                  break;
               case 10:
                  obj = new cl(pars[0],pars[1],pars[2],pars[3],pars[4],pars[5],pars[6],pars[7],pars[8],pars[9]);
                  break;
               case 11:
                  obj = new cl(pars[0],pars[1],pars[2],pars[3],pars[4],pars[5],pars[6],pars[7],pars[8],pars[9],pars[10]);
            }
         }
         catch(e:Error)
         {
            if(!allowError)
            {
               error(e.message);
            }
         }
         return obj;
      }
      
      private function stringToPars(param1:String) : Array
      {
         param1 = param1.replace("[","|");
         param1 = param1.replace("]","|");
         param1 = this.stringReplaceButExclude(param1,",",["|","(",")"],"`",[true,false,false]);
         var _loc2_:Array = param1.split("`");
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            try
            {
               _loc2_[_loc3_] = this.stringToVarWithCalculation(_loc2_[_loc3_]);
               if(_loc2_[_loc3_].indexOf(",") > -1)
               {
                  _loc2_[_loc3_] = this.stringToArray(_loc2_[_loc3_],false);
               }
            }
            catch(er:Error)
            {
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function stringToArray(param1:String, param2:Boolean = true) : *
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(param1.indexOf("[") == 0 && param1.lastIndexOf("]") == param1.length - 1 || !param2)
         {
            if(param2)
            {
               param1 = param1.substr(1,param1.length - 2);
            }
            _loc3_ = param1.split(",");
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               try
               {
                  _loc3_[_loc4_] = this.stringToVarWithCalculation(_loc3_[_loc4_]);
               }
               catch(er:Error)
               {
               }
               _loc4_++;
            }
         }
         else
         {
            _loc3_ = this.stringToVarWithCalculation(_loc3_);
         }
         return _loc3_;
      }
      
      private function stringToArrayItem(param1:String) : *
      {
         var _loc3_:uint = 0;
         var _loc2_:* = param1;
         if(param1.indexOf("[") > -1 && param1.lastIndexOf("]") == param1.length - 1)
         {
            param1 = this.stringReplaceAll(param1,"]");
            _loc2_ = param1.split("[");
            _loc3_ = 1;
            while(_loc3_ < _loc2_.length)
            {
               _loc2_[_loc3_] = this.stringToVarWithCalculation(_loc2_[_loc3_]);
               _loc3_++;
            }
         }
         return _loc2_;
      }
      
      private function stringToVarWithCalculation(param1:*, param2:* = null, param3:Boolean = false) : *
      {
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:String = null;
         var _loc7_:Boolean = false;
         var _loc8_:Array = null;
         var _loc9_:Boolean = false;
         var _loc10_:uint = 0;
         var _loc11_:Array = null;
         var _loc12_:Array = null;
         var _loc13_:uint = 0;
         var _loc14_:Array = null;
         var _loc15_:int = 0;
         var _loc16_:int = 0;
         var _loc17_:uint = 0;
         var _loc18_:int = 0;
         if(param1 == "this")
         {
            return this.main;
         }
         if(param1 == "true")
         {
            return true;
         }
         if(param1 == "false")
         {
            return false;
         }
         if(this.containsCalculation(param1,"[","]") && this.containsCalculation(param1,"(",")"))
         {
            _loc4_ = new Array();
            _loc5_ = 0;
            _loc6_ = "";
            _loc7_ = false;
            _loc8_ = new Array();
            _loc10_ = 0;
            _loc11_ = ["-","+","/","*","%"];
            _loc12_ = [["\"","\""],["[","]"],["(",")"]];
            _loc13_ = 0;
            while(_loc13_ < param1.length)
            {
               _loc9_ = false;
               _loc10_ = 0;
               _loc17_ = 0;
               while(_loc17_ < _loc12_.length)
               {
                  if(param1.charAt(_loc13_) == _loc12_[_loc17_][0])
                  {
                     _loc10_ = 1;
                     break;
                  }
                  if(param1.charAt(_loc13_) == _loc12_[_loc17_][1])
                  {
                     _loc10_ = 2;
                     break;
                  }
                  _loc17_++;
               }
               if(_loc10_ != 0)
               {
                  if(_loc8_.length == 0 || _loc10_ == 1)
                  {
                     _loc7_ = true;
                  }
                  else if(_loc8_[_loc8_.length - 1] == _loc12_[_loc17_][0])
                  {
                     _loc7_ = false;
                     _loc8_.pop();
                  }
                  _loc8_.push(param1.charAt(_loc13_));
               }
               else
               {
                  if(!_loc7_)
                  {
                     _loc18_ = 0;
                     while(!_loc9_ && _loc18_ < _loc11_.length)
                     {
                        if(param1.charAt(_loc13_) == _loc11_[_loc18_])
                        {
                           _loc9_ = true;
                           _loc4_[_loc5_] = _loc18_;
                           _loc5_++;
                        }
                        _loc18_++;
                     }
                  }
                  if(_loc9_)
                  {
                     _loc6_ += "`";
                  }
                  else
                  {
                     _loc6_ += param1.charAt(_loc13_);
                  }
               }
               _loc13_++;
            }
            param1 = _loc6_;
            _loc14_ = param1.split("`");
            _loc15_ = 0;
            while(_loc15_ < _loc14_.length)
            {
               if(!isNaN(_loc14_[_loc15_]))
               {
                  _loc14_[_loc15_] = Number(_loc14_[_loc15_]);
               }
               else if(_loc14_[_loc15_].indexOf("(") > 0)
               {
                  _loc14_[_loc15_] = this.stringToFunc(_loc14_[_loc15_],param2,param3);
               }
               else
               {
                  _loc14_[_loc15_] = this.stringToVar(_loc14_[_loc15_],param2,param3);
               }
               _loc15_++;
            }
            param1 = _loc14_[0];
            _loc5_ = 0;
            _loc16_ = 1;
            while(_loc16_ < _loc14_.length)
            {
               switch(_loc4_[_loc5_])
               {
                  case 0:
                     param1 -= _loc14_[_loc16_];
                     break;
                  case 1:
                     param1 += _loc14_[_loc16_];
                     break;
                  case 2:
                     param1 /= _loc14_[_loc16_];
                     break;
                  case 3:
                     param1 *= _loc14_[_loc16_];
                     break;
                  case 4:
                     param1 %= _loc14_[_loc16_];
               }
               _loc5_++;
               _loc16_++;
            }
         }
         else
         {
            param1 = this.stringReplaceAll(param1,"\"");
            try
            {
               if(param1.indexOf("new") == 0)
               {
                  param1 = this.stringToNewInstance(param1,param3);
               }
               else if(param1.indexOf("(") > 0)
               {
                  param1 = this.stringToFunc(param1,param2,param3);
               }
               else
               {
                  param1 = this.stringToVar(param1,param2,param3);
               }
            }
            catch(er:Error)
            {
            }
         }
         return param1;
      }
      
      private function normalizeCompoundAssignment(param1:Array) : Array
      {
         if(param1[0].indexOf("+") == param1[0].length - 1 || param1[0].indexOf("-") == param1[0].length - 1 || param1[0].indexOf("/") == param1[0].length - 1 || param1[0].indexOf("*") == param1[0].length - 1 || param1[0].indexOf("%") == param1[0].length - 1)
         {
            param1[1] = param1[0] + param1[1];
            param1[0] = param1[0].substr(0,param1[0].length - 1);
         }
         return param1;
      }
      
      private function containsCalculation(param1:String, param2:String = "", param3:String = "") : Boolean
      {
         var _loc6_:int = 0;
         var _loc4_:Array = new Array("+","-","/","*","%");
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc6_ = param1.indexOf(_loc4_[_loc5_]);
            if(_loc6_ != -1 && (param2 == "" || _loc6_ < param1.indexOf(param2) || param1.indexOf(param2) == -1) && (param3 == "" || _loc6_ > param1.indexOf(param3)))
            {
               return true;
            }
            _loc5_++;
         }
         return false;
      }
      
      public function echo(... rest) : void
      {
         var _loc2_:String = null;
         if(rest[rest.length - 1] is String && rest[rest.length - 1].charAt(0) == "#")
         {
            _loc2_ = rest[rest.length - 1];
            rest.pop();
         }
         else
         {
            _loc2_ = "#FFFFFF";
         }
         var _loc3_:String = "";
         var _loc4_:uint = 0;
         while(_loc4_ < rest.length)
         {
            _loc3_ += rest[_loc4_];
            if(_loc4_ < rest.length - 1)
            {
               _loc3_ += " ";
            }
            _loc4_++;
         }
         this.outputField.htmlText += "<font color=\"" + _loc2_ + "\">" + _loc3_ + "</font>\n";
         this.outputField.scrollV = this.outputField.maxScrollV;
      }
      
      public function error(... rest) : void
      {
         rest.push("#FF0000");
         this.echo.apply(null,rest);
      }
      
      public function echoInfo(... rest) : void
      {
         rest.push("#00CCFF");
         this.echo.apply(null,rest);
      }
      
      private function stringReplaceAll(param1:String, param2:String, param3:String = "") : String
      {
         do
         {
            param1 = param1.replace(param2,param3);
         }
         while(param1.indexOf(param2) > -1);
         return param1;
      }
      
      private function stringReplaceButExclude(param1:String, param2:String, param3:Array, param4:String, param5:Array) : String
      {
         var _loc7_:Boolean = false;
         var _loc8_:int = 0;
         var _loc6_:String = "";
         if(this.stringContains(param1,param3))
         {
            _loc7_ = false;
            _loc8_ = 0;
            while(_loc8_ < param1.length)
            {
               if(this.isOneOf(param1.charAt(_loc8_),param3))
               {
                  _loc7_ = !_loc7_;
                  if(!param5[param3.indexOf(param1.charAt(_loc8_))])
                  {
                     _loc6_ += param1.charAt(_loc8_);
                  }
               }
               else if(param1.charAt(_loc8_) == param2 && !_loc7_)
               {
                  _loc6_ += param4;
               }
               else
               {
                  _loc6_ += param1.charAt(_loc8_);
               }
               _loc8_++;
            }
         }
         else
         {
            _loc6_ = this.stringReplaceAll(param1,param2,param4);
         }
         return _loc6_;
      }
      
      private function stringContains(param1:String, param2:Array) : Boolean
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            if(param1.indexOf(param2[_loc3_]) > -1)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      private function isOneOf(param1:String, param2:Array) : Boolean
      {
         var _loc3_:int = 0;
         while(_loc3_ < param2.length)
         {
            if(param1 == param2[_loc3_])
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      private function lastIndexesOf(param1:Array, param2:String, param3:Array, param4:int = -1) : Array
      {
         if(param1 == null)
         {
            param1 = new Array();
         }
         if(param4 == -1)
         {
            param4 = param2.length - 1;
         }
         var _loc5_:int = 0;
         while(_loc5_ < param3.length)
         {
            param1[_loc5_] = param2.lastIndexOf(param3[_loc5_],param4);
            _loc5_++;
         }
         return param1;
      }
      
      private function countChar(param1:String, param2:String) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            if(param1.charAt(_loc4_) == param2)
            {
               _loc3_++;
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function startSlideAnimation(param1:Boolean) : void
      {
         this.main.addEventListener(Event.ENTER_FRAME,this.onSlideAnimationFrame);
         this.isAnimating = true;
         if(param1)
         {
            this.animationTarget = 0;
         }
         else
         {
            this.container.visible = true;
            this.animationTarget = -this.outputField.height - this.inputField.height;
         }
      }
      
      private function finishSlideAnimation() : void
      {
         this.container.y = this.animationTarget;
         this.main.removeEventListener(Event.ENTER_FRAME,this.onSlideAnimationFrame);
         this.isAnimating = false;
      }
      
      private function onSlideAnimationFrame(param1:Event) : void
      {
         if(this.container.y <= this.animationTarget)
         {
            this.container.y += this.slideSpeed;
            if(this.container.y >= this.animationTarget)
            {
               this.finishSlideAnimation();
            }
         }
         else if(this.container.y >= this.animationTarget)
         {
            this.container.y -= this.slideSpeed;
            if(this.container.y <= this.animationTarget)
            {
               this.finishSlideAnimation();
               this.container.visible = false;
            }
         }
      }
      
      private function toggleFullscreenConsole() : void
      {
         if(this.consoleHeight != this.main.stage.stageHeight)
         {
            this.consoleHeight = this.main.stage.stageHeight;
         }
         else
         {
            this.consoleHeight = this.consoleHeight_default;
         }
         if(this.slideAnimation)
         {
            this.main.addEventListener(Event.ENTER_FRAME,this.onResizeAnimationFrame);
            this.isAnimating = true;
            this.animationTarget = this.consoleHeight - 20;
            this.autoCompleteField.visible = false;
         }
         else
         {
            this.outputField.height = this.consoleHeight - 20;
            this.inputField.y = this.outputField.height;
         }
      }
      
      private function finishResizeAnimation() : void
      {
         this.outputField.height = this.consoleHeight - 20;
         this.inputField.y = this.outputField.height;
         this.autoCompleteField.y = this.inputField.y + this.inputField.height;
         this.outputField.scrollV = this.outputField.maxScrollV;
         this.main.removeEventListener(Event.ENTER_FRAME,this.onResizeAnimationFrame);
         this.isAnimating = false;
      }
      
      private function onResizeAnimationFrame(param1:Event) : void
      {
         if(this.outputField.height <= this.animationTarget)
         {
            this.outputField.height += this.slideSpeed;
            this.inputField.y = this.outputField.height;
            if(this.outputField.height >= this.animationTarget)
            {
               this.finishResizeAnimation();
            }
         }
         else if(this.outputField.height >= this.animationTarget)
         {
            this.outputField.height -= this.slideSpeed;
            this.inputField.y = this.outputField.height;
            this.outputField.scrollV = this.outputField.maxScrollV;
            if(this.outputField.height <= this.animationTarget)
            {
               this.finishResizeAnimation();
            }
         }
      }
      
      public function startTrace(param1:String) : void
      {
         var _loc2_:int = int(this.traceVars.length);
         param1 = param1.replace("trace:","");
         if(param1 == "fps")
         {
            addEventListener(Event.ENTER_FRAME,this.updateFpsCounter);
         }
         var _loc3_:Array = param1.split(",");
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            if(this.traceVars.indexOf(_loc3_[_loc4_]) == -1)
            {
               this.traceVars.push(_loc3_[_loc4_]);
            }
            _loc4_++;
         }
         if(_loc2_ == 0 && this.traceVars.length != 0)
         {
            this.tracer.addEventListener(Event.ENTER_FRAME,this.traceUpdate);
         }
      }
      
      public function stopTrace(param1:String) : void
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         param1 = param1.replace("stoptrace:","");
         removeEventListener(Event.ENTER_FRAME,this.updateFpsCounter);
         if(param1 == "all")
         {
            this.traceVars = new Array();
         }
         else
         {
            _loc2_ = param1.split(",");
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               _loc4_ = 0;
               while(_loc4_ < this.traceVars.length)
               {
                  if(this.traceVars[_loc4_] == _loc2_[_loc3_])
                  {
                     this.traceVars.splice(_loc4_,1);
                  }
                  _loc4_++;
               }
               _loc3_++;
            }
         }
         if(this.traceVars.length == 0)
         {
            this.tracer.removeEventListener(Event.ENTER_FRAME,this.traceUpdate);
            this.tracer.visible = false;
            this.tracerNames.visible = false;
         }
      }
      
      private function traceUpdate(param1:Event) : void
      {
         var _loc2_:String = null;
         var _loc3_:uint = 0;
         var _loc4_:String = null;
         var _loc5_:String = null;
         if(this.tracerActualTrace)
         {
            if(this.tracerOneCiclePerLine)
            {
               _loc4_ = "";
            }
            _loc3_ = 0;
            while(_loc3_ < this.traceVars.length)
            {
               if(this.traceVars[_loc3_] != "fps" || this.tracerActualTraceFPS)
               {
                  _loc5_ = this.tracerActualTraceLayout;
                  _loc2_ = this.traceVars[_loc3_];
                  _loc5_ = _loc5_.replace("name",_loc2_);
                  if(_loc2_ == "fps")
                  {
                     _loc5_ = _loc5_.replace("value",this.fps);
                  }
                  else
                  {
                     _loc5_ = _loc5_.replace("value",this.stringToVarWithCalculation(this.traceVars[_loc3_]));
                  }
                  if(this.tracerOneCiclePerLine)
                  {
                     _loc4_ += _loc5_ + this.tracerOneCiclePerLine_seperator;
                  }
               }
               _loc3_++;
            }
            if(this.tracerOneCiclePerLine)
            {
            }
         }
         if(this.tracerView)
         {
            this.tracer.visible = true;
            this.tracerNames.visible = true;
            this.tracer.text = "";
            this.tracerNames.text = "";
            _loc3_ = 0;
            while(_loc3_ < this.traceVars.length)
            {
               _loc2_ = this.traceVars[_loc3_];
               this.tracerNames.appendText(_loc2_ + "\n");
               if(_loc2_ == "fps")
               {
                  this.tracer.appendText(this.fps + "\n");
               }
               else
               {
                  this.tracer.appendText(this.stringToVarWithCalculation(this.traceVars[_loc3_]) + "\n");
               }
               _loc3_++;
            }
            this.tracerNames.x = this.tracerAlignX - this.tracerNames.width;
            this.tracer.x = this.tracerNames.x - this.tracer.width - 10;
            if(this.tracerAlignY < this.outputField.height + this.inputField.height)
            {
               this.tracer.y = this.container.y + this.inputField.y + this.inputField.height + this.tracerAlignY;
               this.tracerNames.y = this.container.y + this.inputField.y + this.inputField.height + this.tracerAlignY;
            }
            else
            {
               this.tracer.y = this.tracerAlignY;
               this.tracerNames.y = this.tracerAlignY;
            }
         }
         else
         {
            this.tracer.visible = false;
            this.tracerNames.visible = false;
         }
      }
      
      private function updateFpsCounter(param1:Event) : void
      {
         var _loc4_:Number = NaN;
         ++this.fpsFrameCount;
         var _loc2_:uint = uint(getTimer());
         var _loc3_:uint = _loc2_ - this.fpsLastTime;
         if(_loc3_ >= 1000)
         {
            _loc4_ = this.fpsFrameCount / _loc3_ * 1000;
            this.fps = _loc4_.toFixed(1);
            this.fpsFrameCount = 0;
            this.fpsLastTime = _loc2_;
         }
      }
   }
}

