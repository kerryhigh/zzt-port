program OopScriptEntryProbe;
uses Crt, Video, GameVars, Oop, Game;
const caseCount = 5;
var
	position, caseId: integer;
	script: string[80];
	output: text;

{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}

procedure SetCase(caseId: integer);
begin
	WorldCreate;
	BoardCreate;
	Board.StatCount := 1;
	Board.Stats[1].X := 10;
	Board.Stats[1].Y := 10;
	Board.Stats[1].Cycle := 3;
	Board.Stats[1].DataPos := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[10][10].Element := E_OBJECT;
	Board.Tiles[10][10].Color := $2A;
	Board.Tiles[11][10].Element := E_EMPTY;
	Board.Tiles[11][10].Color := $70;
	case caseId of
		1: script := '@SENDER' + #13 + '#CYCLE 9' + #13 + '#END' + #13;
		2: script := '/EAST' + #13 + '#END' + #13;
		3: script := '?EAST' + #13 + '#END' + #13;
		4: script := '?EAST #CYCLE 9' + #13;
		5: script := '#' + #13 + '#CYCLE 9' + #13 + '#END' + #13;
	end;
	GetMem(Board.Stats[1].Data, Length(script));
	Move(script[1], Board.Stats[1].Data^, Length(script));
	Board.Stats[1].DataLen := Length(script);
	position := 0;
end;

procedure Capture(caseId: integer);
begin
	WriteLn(output, caseId, ' ', position, ' ', Board.Stats[1].Cycle,
		' ', Board.Stats[1].X, ' ', Board.Stats[1].Y,
		' ', Board.Tiles[10][10].Element, ' ', Board.Tiles[10][10].Color,
		' ', Board.Tiles[11][10].Element, ' ', Board.Tiles[11][10].Color,
		' ', Board.Stats[1].Under.Element, ' ', Board.Stats[1].Under.Color);
end;

begin
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	New(IoTmpBuf);
	WorldCreate;
	Assign(output, 'OOPENT.OUT');
	Rewrite(output);
	for caseId := 1 to caseCount do begin
		SetCase(caseId);
		OopExecute(1, position, 'Entry probe');
		Capture(caseId);
		FreeMem(Board.Stats[1].Data, Board.Stats[1].DataLen);
	end;
	Close(output);
	Dispose(IoTmpBuf);
end.
