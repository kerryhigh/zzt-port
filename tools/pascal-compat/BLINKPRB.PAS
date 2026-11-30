program BlinkWallProbe;
uses Crt, Video, GameVars, Elements, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
	output: text;
	caseId: integer;

procedure WriteField(value: integer);
begin
	Write(output, value, ' ');
end;

procedure SetPlayer(x, y: integer);
begin
	Board.Stats[0].X := x;
	Board.Stats[0].Y := y;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	Board.Tiles[x][y].Element := E_PLAYER;
	Board.Tiles[x][y].Color := ElementDefs[E_PLAYER].Color;
end;

procedure SetTile(x, y, element, color: integer);
begin
	Board.Tiles[x][y].Element := element;
	Board.Tiles[x][y].Color := color;
end;

procedure RunCase(caseId: integer);
var
	ix, iy: integer;
	timerStatId: integer;
	i: integer;
begin
	BoardCreate;
	World.Info.Health := 100;
	World.Info.BoardTimeSec := 0;
	Board.StatCount := 1;
	Board.Stats[0].X := 5;
	Board.Stats[0].Y := 5;
	Board.Stats[0].Under.Element := E_EMPTY;
	Board.Stats[0].Under.Color := $70;
	SetPlayer(5, 5);
	Board.Stats[1].X := 20;
	Board.Stats[1].Y := 10;
	Board.Stats[1].StepX := 0;
	Board.Stats[1].StepY := 1;
	Board.Stats[1].P1 := 0;
	Board.Stats[1].P2 := 1;
	Board.Stats[1].P3 := 0;
	Board.Stats[1].Under.Element := E_EMPTY;
	Board.Stats[1].Under.Color := $70;
	Board.Tiles[20][10].Element := E_BLINK_WALL;
	Board.Tiles[20][10].Color := 7;
	CurrentStatTicked := 1;

	case caseId of
		1: begin { existing delay decrements without firing }
			Board.Stats[1].P3 := 3;
		end;
		2: begin { P3=0 initializes from P1, then takes the delay path }
			Board.Stats[1].P1 := 2;
		end;
		3: begin { horizontal ray grows until a solid boundary }
			Board.Stats[1].StepX := 1;
			Board.Stats[1].StepY := 0;
			SetTile(23, 10, E_SOLID, $70);
		end;
		4: begin { same-color ray cells are cleared before the boundary }
			Board.Stats[1].StepX := 1;
			Board.Stats[1].StepY := 0;
			SetTile(21, 10, E_BLINK_RAY_EW, 7);
			SetTile(22, 10, E_BLINK_RAY_EW, 7);
			SetTile(23, 10, E_SOLID, $70);
		end;
		5: begin { wrong-color ray reaches the regular first-target path }
			Board.Stats[1].StepX := 1;
			Board.Stats[1].StepY := 0;
			SetTile(21, 10, E_BLINK_RAY_EW, 8);
			SetTile(22, 10, E_SOLID, $70);
		end;
		6: begin { destructible Gem is damaged, then ray propagation continues }
			Board.Stats[1].StepX := 1;
			Board.Stats[1].StepY := 0;
			SetTile(21, 10, E_GEM, $0E);
			SetTile(22, 10, E_SOLID, $70);
		end;
		7: begin { non-destructible first target is left intact }
			Board.Stats[1].StepX := 1;
			Board.Stats[1].StepY := 0;
			SetTile(21, 10, E_SOLID, $70);
		end;
		8: begin { horizontal ray pushes player into the upper empty tile }
			Board.Stats[1].StepX := 1;
			Board.Stats[1].StepY := 0;
			SetPlayer(21, 10);
			SetTile(21, 11, E_SOLID, $70);
			SetTile(22, 10, E_SOLID, $70);
		end;
		9: begin { horizontal ray uses its lower fallback when upper is blocked }
			Board.Stats[1].StepX := 1;
			Board.Stats[1].StepY := 0;
			SetPlayer(21, 10);
			SetTile(21, 9, E_SOLID, $70);
			SetTile(22, 10, E_SOLID, $70);
		end;
		10: begin { horizontal ray cannot push, repeatedly damaging the player }
			Board.Stats[1].StepX := 1;
			Board.Stats[1].StepY := 0;
			SetPlayer(21, 10);
			SetTile(21, 9, E_SOLID, $70);
			SetTile(21, 11, E_SOLID, $70);
		end;
		11: begin { vertical ray pushes player to the right }
			SetPlayer(20, 11);
			SetTile(19, 11, E_SOLID, $70);
			SetTile(20, 12, E_SOLID, $70);
		end;
		12: begin { original vertical fallback checks left then moves right }
			SetPlayer(20, 11);
			SetTile(21, 11, E_SOLID, $70);
			SetTile(20, 12, E_SOLID, $70);
		end;
		13: begin { vertical ray cannot push and repeatedly damages the player }
			SetPlayer(20, 11);
			SetTile(19, 11, E_SOLID, $70);
			SetTile(21, 11, E_SOLID, $70);
			SetTile(20, 12, E_SOLID, $70);
		end;
		14: begin { same-color north-south rays are cleared }
			SetTile(20, 11, E_BLINK_RAY_NS, 7);
			SetTile(20, 12, E_BLINK_RAY_NS, 7);
			SetTile(20, 13, E_SOLID, $70);
		end;
		15: begin { destructible vertical Gem is damaged before propagation }
			SetTile(20, 11, E_GEM, $0E);
			SetTile(20, 12, E_SOLID, $70);
		end;
	end;

	ElementDefs[E_BLINK_WALL].TickProc(1);
	timerStatId := GetStatIdAt(0, 0);
	WriteField(caseId);
	WriteField(Board.Stats[0].X);
	WriteField(Board.Stats[0].Y);
	WriteField(World.Info.Health);
	WriteField(Board.StatCount);
	WriteField(CurrentStatTicked);
	if timerStatId > 0 then
		WriteField(Board.Stats[timerStatId].P2)
	else
		WriteField(-1);
	WriteField(Length(Board.Info.Message));
	for i := 1 to 5 do
		if i <= Length(Board.Info.Message) then
			WriteField(Ord(Board.Info.Message[i]))
		else
			WriteField(-1);
	WriteField(Board.Stats[0].Under.Element);
	WriteField(Board.Stats[0].Under.Color);
	WriteField(Board.Stats[1].X);
	WriteField(Board.Stats[1].Y);
	WriteField(Board.Stats[1].P1);
	WriteField(Board.Stats[1].P2);
	WriteField(Board.Stats[1].P3);
	for i := 0 to 4 do begin
		ix := Board.Stats[1].X + (i * Board.Stats[1].StepX);
		iy := Board.Stats[1].Y + (i * Board.Stats[1].StepY);
		WriteField(Board.Tiles[ix][iy].Element);
		WriteField(Board.Tiles[ix][iy].Color);
	end;
	ix := Board.Stats[1].X + Board.Stats[1].StepX;
	iy := Board.Stats[1].Y + Board.Stats[1].StepY;
	WriteField(Board.Tiles[ix + 1][iy].Element);
	WriteField(Board.Tiles[ix + 1][iy].Color);
	WriteField(Board.Tiles[ix - 1][iy].Element);
	WriteField(Board.Tiles[ix - 1][iy].Color);
	WriteField(Board.Tiles[ix][iy - 1].Element);
	WriteField(Board.Tiles[ix][iy - 1].Color);
	WriteField(Board.Tiles[ix][iy + 1].Element);
	WriteField(Board.Tiles[ix][iy + 1].Color);
	WriteField(Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Element);
	WriteField(Board.Tiles[Board.Stats[0].X][Board.Stats[0].Y].Color);
	WriteLn(output);
end;

begin
	New(IoTmpBuf);
	VideoWriteText := QuietWrite;
	TickSpeed := 4;
	TickTimeDuration := TickSpeed * 2;
	WorldCreate;
	Assign(output, 'BLINKPRB.OUT');
	Rewrite(output);
	for caseId := 1 to 15 do
		RunCase(caseId);
	Close(output);
end.
