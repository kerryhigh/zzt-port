program BindWindowLifetimeProbe;
uses Crt, Video, GameVars, Oop, Game, TxtWind;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
type
	TString255 = string[255];
	PString255 = ^TString255;
const
	targetSource: string[255] = '@TARGET'#13'#CYCLE 9'#13'#END'#13;
var
	output: text;
	sourceText: string[255];
	outputName: string[20];
	windowLines: array[1 .. 3] of TTextWindowLine;
	testWindow: TTextWindowState;
	aliasData: pointer;
	lineData: array[1 .. 3] of pointer;
	aliasView: PString255;
	newDataView: PString255;
	newDataPointer: pointer;
	dataSize, errorCode, position, fieldIndex, i: integer;

procedure OutValue(value: integer);
begin
	if fieldIndex > 0 then Write(output, ' ');
	Write(output, value);
	fieldIndex := fieldIndex + 1;
end;

procedure OutAliasBytes;
begin
	OutValue(Length(aliasView^));
	OutValue(Ord(aliasView^[1]));
	OutValue(Ord(aliasView^[2]));
	OutValue(Ord(aliasView^[13]));
	OutValue(Ord(aliasView^[48]));
end;

begin
	if ParamCount <> 1 then Halt(2);
	Val(ParamStr(1), dataSize, errorCode);
	if errorCode <> 0 then Halt(3);
	sourceText := '#BIND TARGET'#13'#CYCLE 5'#13'#END'#13;
	while Length(sourceText) < dataSize do sourceText := sourceText + 'X';
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	WorldCreate;
	BoardCreate;
	Board.StatCount := 3;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Tiles[10][10].Element := E_OBJECT;
	GetMem(Board.Stats[1].Data, Length(sourceText));
	Move(sourceText[1], Board.Stats[1].Data^, Length(sourceText));
	Board.Stats[1].DataLen := Length(sourceText);
	aliasData := Board.Stats[1].Data;
	Board.Stats[2].X := 11;
	Board.Stats[2].Y := 10;
	Board.Tiles[11][10].Element := E_OBJECT;
	GetMem(Board.Stats[2].Data, Length(targetSource));
	Move(targetSource[1], Board.Stats[2].Data^, Length(targetSource));
	Board.Stats[2].DataLen := Length(targetSource);
	Board.Stats[3].X := 12;
	Board.Stats[3].Y := 10;
	Board.Tiles[12][10].Element := E_OBJECT;
	Board.Stats[3].Data := aliasData;
	Board.Stats[3].DataLen := Board.Stats[1].DataLen;
	position := 0;
	OopExecute(1, position, 'Bind window lifetime');
	TextWindowInitState(testWindow);
	windowLines[1] := 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA';
	windowLines[2] := 'BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB';
	windowLines[3] := 'CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC';
	for i := 1 to 3 do TextWindowAppend(testWindow, windowLines[i]);
	for i := 1 to 3 do lineData[i] := testWindow.Lines[i];
	aliasView := aliasData;
	outputName := 'BWL' + ParamStr(1) + '.OUT';
	Assign(output, outputName);
	Rewrite(output);
	fieldIndex := 0;
	OutValue(dataSize);
	OutValue(Board.Stats[1].Cycle);
	OutValue(testWindow.LineCount);
	for i := 1 to 3 do begin
		OutValue(Ord(testWindow.Lines[i] = aliasData));
		OutValue(Length(testWindow.Lines[i]^));
		OutValue(Ord(testWindow.Lines[i]^[1]));
		OutValue(Ord(testWindow.Lines[i]^[50]));
	end;
	OutAliasBytes;
	TextWindowFree(testWindow);
	OutValue(testWindow.LineCount);
	OutAliasBytes;
	Board.Tiles[13][10].Element := E_EMPTY;
	AddStat(13, 10, E_OBJECT, $0F, 1, Board.Stats[3]);
	OutValue(Board.StatCount);
	OutValue(Board.Stats[4].X);
	OutValue(Board.Stats[4].Y);
	OutValue(Board.Stats[4].Cycle);
	OutValue(Board.Stats[4].DataPos);
	OutValue(Board.Stats[4].DataLen);
	OutValue(Board.Stats[4].Under.Element);
	OutValue(Board.Stats[4].Under.Color);
	OutValue(Ord(Board.Stats[4].Data <> nil));
	OutValue(Ord(Board.Stats[4].Data = aliasData));
	for i := 1 to 3 do OutValue(Ord(Board.Stats[4].Data = lineData[i]));
	OutAliasBytes;
	if Board.Stats[4].Data <> nil then begin
		newDataPointer := Board.Stats[4].Data;
		newDataView := newDataPointer;
		OutValue(Ord(newDataView^[0]));
		OutValue(Ord(newDataView^[1]));
		OutValue(Ord(newDataView^[12]));
		OutValue(Ord(newDataView^[47]));
	end else begin
		OutValue(0);
		OutValue(0);
		OutValue(0);
		OutValue(0);
	end;
	OutValue(Board.Stats[1].Cycle);
	WriteLn(output);
	Close(output);
end.
