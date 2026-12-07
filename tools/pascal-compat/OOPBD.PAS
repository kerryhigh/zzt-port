program OopBecomeDieProbe;
uses Crt, Video, GameVars, Oop, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;

procedure RunCase(id: integer);
	var
		script: string[255];
		position: integer;
	begin
		WorldCreate;
		BoardCreate;
		Board.StatCount := 1;
		if id = 3 then
			Board.Stats[1] := StatTemplateDefault;
		Board.Stats[1].X := 10;
		Board.Stats[1].Y := 10;
		Board.Stats[1].Cycle := 3;
		Board.Stats[1].P1 := 77;
		Board.Stats[1].P2 := 2;
		Board.Stats[1].DataPos := 0;
		if id = 3 then
			Board.Stats[1].Under := Board.Tiles[10][10];
		Board.Tiles[10][10].Element := E_OBJECT;
		Board.Tiles[10][10].Color := $2A;
		if id = 1 then
			script := '#BECOME SOLID' + #13
		else if id = 2 then
			script := '#DIE' + #13
		else
			script := '#BECOME TIGER' + #13;
		GetMem(Board.Stats[1].Data, Length(script));
		Move(script[1], Board.Stats[1].Data^, Length(script));
		Board.Stats[1].DataLen := Length(script);
		position := 0;
		OopExecute(1, position, 'BECOME/DIE probe');
		if id = 3 then
			WriteLn(output, id, ' ', Ord(Board.Tiles[10][10].Element), ' ',
				Board.Tiles[10][10].Color, ' ', Board.StatCount, ' ', position,
				' ', Board.Stats[1].X, ' ', Board.Stats[1].Y, ' ',
				Board.Stats[1].Cycle, ' ', Board.Stats[1].StepX, ' ',
				Board.Stats[1].StepY, ' ', Board.Stats[1].P1, ' ',
				Board.Stats[1].P2, ' ', Board.Stats[1].P3, ' ',
				Board.Stats[1].Follower, ' ', Board.Stats[1].Leader, ' ',
				Board.Stats[1].DataLen, ' ', Board.Stats[1].DataPos, ' ',
				Ord(Board.Stats[1].Data = nil), ' ',
				Ord(Board.Stats[1].Under.Element), ' ',
				Board.Stats[1].Under.Color, ' ',
				Board.Stats[0].X, ' ', Board.Stats[0].Y)
		else
			WriteLn(output, id, ' ', Ord(Board.Tiles[10][10].Element), ' ',
				Board.Tiles[10][10].Color, ' ', Board.StatCount, ' ', position,
				' ', Board.Stats[0].X, ' ', Board.Stats[0].Y);
	end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	Assign(output, 'OOPBD.OUT');
	Rewrite(output);
	RunCase(1);
	RunCase(2);
	RunCase(3);
	Close(output);
	Dispose(IoTmpBuf);
end.
