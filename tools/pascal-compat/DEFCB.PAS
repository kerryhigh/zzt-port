program DefaultElementCallbacksProbe;
uses Crt, GameVars, Elements, Game;
var
	output: text;
	ch: byte;
	deltaX, deltaY: integer;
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
	ElementDefs[E_EMPTY].TouchProc(4, 5, 1, deltaX, deltaY);
	ElementDefs[E_EMPTY].DrawProc(4, 5, ch);
	Assign(output, 'DEFCB.OUT');
	Rewrite(output);
	WriteLn(output, Ord(ch), ' ', deltaX, ' ', deltaY, ' ', CurrentTick, ' ',
		World.Info.Health, ' ', Board.Tiles[4][5].Color, ' ',
		Ord(ElementDefs[E_EMPTY].HasDrawProc));
	Close(output);
	Dispose(IoTmpBuf);
end.
