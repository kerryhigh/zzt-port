program BoardBorderOutputProbe;
uses Crt, Video, GameVars, Elements, Game, Sounds;
var
	output: text;
	passNo, writeCount, x, y: integer;
{$F+}
procedure CaptureWrite(videoX, videoY, color: byte; text: TVideoLine);
begin
	WriteLn(output, 'border ', passNo, ' ', writeCount, ' ', videoX, ' ', videoY,
		' ', Length(text), ' ', color, ' ', Ord(text[1]), ' ',
		Board.Tiles[videoX + 1][videoY + 1].Element, ' ',
		Board.Tiles[videoX + 1][videoY + 1].Color);
	Inc(writeCount);
end;
{$F-}

procedure SetupBorderTiles;
begin
	for x := 1 to BOARD_WIDTH do begin
		Board.Tiles[x][1].Element := E_NORMAL;
		Board.Tiles[x][1].Color := (x * 7 + 11) and $FF;
		Board.Tiles[x][BOARD_HEIGHT].Element := E_NORMAL;
		Board.Tiles[x][BOARD_HEIGHT].Color := (x * 11 + $23) and $FF;
	end;
	for y := 1 to BOARD_HEIGHT do begin
		Board.Tiles[1][y].Element := E_NORMAL;
		Board.Tiles[1][y].Color := (y * 13 + $31) and $FF;
		Board.Tiles[BOARD_WIDTH][y].Element := E_NORMAL;
		Board.Tiles[BOARD_WIDTH][y].Color := (y * 17 + $47) and $FF;
	end;
	Board.Tiles[5][1].Element := E_PLAYER;
	Board.Tiles[5][1].Color := $1F;
	Board.Tiles[6][1].Element := E_PASSAGE;
	Board.Tiles[6][1].Color := $2E;
	Board.Tiles[7][1].Element := E_TORCH;
	Board.Tiles[7][1].Color := $3D;
	Board.Tiles[8][1].Element := E_TEXT_BLUE;
	Board.Tiles[8][1].Color := $E7;
	Board.Tiles[10][1].Element := E_NORMAL;
	Board.Tiles[10][1].Color := $51;
end;

begin
	New(IoTmpBuf);
	TickSpeed := 4;
	WorldCreate;
	SoundUninstall;
	ElementDefs[E_PLAYER].Character := #2;
	VideoWriteText := CaptureWrite;
	Assign(output, 'BORDRPR.OUT');
	Rewrite(output);
	for passNo := 0 to 3 do begin
		BoardCreate;
		SetupBorderTiles;
		Board.Info.IsDark := true;
		Board.Stats[0].X := 10;
		if passNo = 0 then
			Board.Stats[0].Y := 6
		else
			Board.Stats[0].Y := 5;
		if passNo >= 2 then begin
			World.Info.TorchTicks := 0;
			ForceDarknessOff := true;
			VideoMonochrome := passNo = 3;
		end else begin
			World.Info.TorchTicks := 1;
			ForceDarknessOff := false;
			VideoMonochrome := false;
		end;
		CurrentTick := 7;
		writeCount := 0;
		BoardDrawBorder;
	end;
	Close(output);
end.
