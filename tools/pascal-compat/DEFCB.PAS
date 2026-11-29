program DefaultElementCallbacksProbe;
uses Crt, GameVars, Elements, Game;
var
	output: text;
	ch: byte;
	deltaX, deltaY: integer;
	tickTick, tickHealth, tickColor: integer;
	touchDeltaX, touchDeltaY, touchTick, touchHealth, touchColor: integer;
begin
	New(IoTmpBuf);
	WorldCreate;
	CurrentTick := 123;
	World.Info.Health := 73;
	Board.Tiles[4][5].Color := $B2;
	ch := Ord('Z');
	deltaX := 7;
	deltaY := -5;
	ElementDefs[E_EMPTY].TickProc(0);
	tickTick := CurrentTick;
	tickHealth := World.Info.Health;
	tickColor := Board.Tiles[4][5].Color;
	ElementDefs[E_EMPTY].TouchProc(4, 5, 1, deltaX, deltaY);
	touchDeltaX := deltaX;
	touchDeltaY := deltaY;
	touchTick := CurrentTick;
	touchHealth := World.Info.Health;
	touchColor := Board.Tiles[4][5].Color;
	ElementDefs[E_EMPTY].DrawProc(4, 5, ch);
	Assign(output, 'DEFCB.OUT');
	Rewrite(output);
	WriteLn(output, tickTick, ' ', tickHealth, ' ', tickColor, ' ',
		touchDeltaX, ' ', touchDeltaY, ' ', touchTick, ' ', touchHealth, ' ', touchColor, ' ',
		Ord(ch), ' ', CurrentTick, ' ', World.Info.Health, ' ', Board.Tiles[4][5].Color, ' ',
		Ord(ElementDefs[E_EMPTY].HasDrawProc));
	Close(output);
	Dispose(IoTmpBuf);
end.
