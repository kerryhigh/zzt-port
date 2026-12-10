program OopEntryPushProbe;
uses Crt, Video, GameVars, Oop, Game;
const fieldCount = 25;
var
	caseId, errorCode, position, x, i, fieldIndex: integer;
	fields: array[1..fieldCount] of integer;
	script: string[32];
	outputFile: string[20];
	output: text;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

procedure AddField(value: integer);
begin
	fieldIndex := fieldIndex + 1;
	if fieldIndex > fieldCount then
		Halt(2);
	fields[fieldIndex] := value;
end;

begin
	Val(ParamStr(1), caseId, errorCode);
	if (errorCode <> 0) or (caseId < 1) or (caseId > 6) then
		Halt(1);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	WorldCreate;
	BoardCreate;
	for x := 0 to BOARD_WIDTH do begin
		Board.Tiles[x][10].Element := E_EMPTY;
		Board.Tiles[x][10].Color := 0;
	end;
	Board.StatCount := 2;
	Board.Stats[0] := StatTemplateDefault;
	Board.Stats[1] := StatTemplateDefault;
	Board.Stats[2] := StatTemplateDefault;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 3;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Stats[2].X := 11;
	Board.Stats[2].Y := 10;
	Board.Stats[2].Cycle := ElementDefs[E_BOULDER].Cycle;
	Board.Stats[2].Under.Element := E_EMPTY;
	Board.Stats[2].Under.Color := $17;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $2A;
	Board.Tiles[11][10].Element := E_BOULDER;
	Board.Tiles[11][10].Color := $2A;
	Board.Tiles[12][10].Color := $17;
	Board.Tiles[13][10].Color := $19;
	if (caseId = 3) or (caseId = 4) or (caseId = 6) then begin
		Board.Tiles[12][10].Element := E_SOLID;
		Board.Tiles[12][10].Color := $0F;
	end;
	case caseId of
		1: script := '/EAST' + #13 + '#END' + #13;
		2: script := '?EAST' + #13 + '#END' + #13;
		3: script := '/EAST' + #13 + '#END' + #13;
		4: script := '?EAST' + #13 + '#END' + #13;
		5: script := '#TRY EAST' + #13 + '#END' + #13;
		6: script := '#TRY EAST #CYCLE 5' + #13;
	end;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	position := 0;
	OopExecute(1, position, 'Directional push entry probe');

	fieldIndex := 0;
	AddField(caseId);
	AddField(position);
	AddField(Board.StatCount);
	AddField(Board.Stats[1].X);
	AddField(Board.Stats[1].Y);
	AddField(Board.Stats[1].DataPos);
	AddField(Board.Stats[1].Cycle);
	AddField(Board.Stats[1].Under.Element);
	AddField(Board.Stats[1].Under.Color);
	for x := 10 to 13 do begin
		AddField(Board.Tiles[x][10].Element);
		AddField(Board.Tiles[x][10].Color);
	end;
	AddField(Board.Stats[2].X);
	AddField(Board.Stats[2].Y);
	AddField(Board.Stats[2].StepX);
	AddField(Board.Stats[2].StepY);
	AddField(Board.Stats[2].Cycle);
	AddField(Board.Stats[2].DataPos);
	AddField(Board.Stats[2].Under.Element);
	AddField(Board.Stats[2].Under.Color);
	if fieldIndex <> fieldCount then
		Halt(3);

	outputFile := 'OOPBENT.OUT';
	outputFile[6] := Chr(Ord('0') + caseId);
	Assign(output, outputFile);
	Rewrite(output);
	Write(output, fields[1]);
	for i := 2 to fieldCount do
		Write(output, ' ', fields[i]);
	WriteLn(output);
	Close(output);
	FreeMem(Board.Stats[1].Data, Board.Stats[1].DataLen);
	Dispose(IoTmpBuf);
end.
