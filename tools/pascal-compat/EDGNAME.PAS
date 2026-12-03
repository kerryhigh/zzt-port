program EditorGetBoardNameProbe;
uses Crt, GameVars, Game, Editor;

type
	TBoardNameBytes = array[0..50] of byte;

var
	outputFile: text;
	boardNameZero: TBoardNameBytes;
	boardNameTwo: TBoardNameBytes;
	firstField: boolean;

procedure WriteField(value: byte);
begin
	if not firstField then Write(outputFile, ' ');
	Write(outputFile, value);
	firstField := false;
end;

procedure WriteName(value: TString50);
var
	i: integer;
begin
	WriteField(Byte(Length(value)));
	for i := 1 to Length(value) do WriteField(Ord(value[i]));
end;

begin
	New(IoTmpBuf);
	WorldCreate;
	World.BoardCount := 2;
	World.Info.CurrentBoard := 1;
	Board.Name := 'ACTIVE';

	FillChar(boardNameZero, SizeOf(boardNameZero), $A0);
	boardNameZero[0] := 5;
	boardNameZero[1] := Ord('B');
	boardNameZero[2] := Ord('O');
	boardNameZero[3] := Ord('A');
	boardNameZero[4] := Ord('R');
	boardNameZero[5] := Ord('D');
	GetMem(World.BoardData[0], SizeOf(boardNameZero));
	World.BoardLen[0] := SizeOf(boardNameZero);
	Move(boardNameZero, World.BoardData[0]^, SizeOf(boardNameZero));

	FillChar(boardNameTwo, SizeOf(boardNameTwo), $D0);
	boardNameTwo[0] := 7;
	boardNameTwo[1] := Ord('S');
	boardNameTwo[2] := Ord('E');
	boardNameTwo[3] := Ord('V');
	boardNameTwo[4] := Ord('E');
	boardNameTwo[5] := Ord('N');
	boardNameTwo[6] := Ord('!');
	boardNameTwo[7] := Ord('!');
	GetMem(World.BoardData[2], SizeOf(boardNameTwo));
	World.BoardLen[2] := SizeOf(boardNameTwo);
	Move(boardNameTwo, World.BoardData[2]^, SizeOf(boardNameTwo));

	Assign(outputFile, 'EDGNAME.OUT');
	Rewrite(outputFile);
	firstField := true;
	WriteName(EditorGetBoardName(0, true));
	WriteName(EditorGetBoardName(1, false));
	WriteName(EditorGetBoardName(0, false));
	WriteName(EditorGetBoardName(2, false));
	WriteLn(outputFile);
	Close(outputFile);
end.
