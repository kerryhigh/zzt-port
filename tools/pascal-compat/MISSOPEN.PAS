program MISSOPEN;
{ Diagnostic only: load the existing missing-trailing-board fixture and call
  the original BoardOpen on board 1. The board's serialized length is zero.
  No Pascal gameplay routine is changed. Optional retained heap fill only
  varies allocation history; output is observational and intentionally not
  asserted as a portable numeric result. }
uses Crt, Video, GameVars, Game;
{$F+}
procedure QuietWrite(x, y, color: byte; text: TVideoLine);
begin
end;
{$F-}
var
  output: text;
  loaded: boolean;
  boardId, fillerBytes, parseResult: integer;
  fillerPattern: byte;
  patternText: string[8];
  filler: pointer;
begin
  VideoWriteText := QuietWrite;
  TickSpeed := 4;
  fillerBytes := 0;
  fillerPattern := 0;
  if ParamCount >= 2 then Val(ParamStr(2), fillerBytes, parseResult);
  if ParamCount >= 3 then begin
    patternText := ParamStr(3);
    if Length(patternText) > 0 then fillerPattern := Ord(patternText[1]);
  end;
  if fillerBytes > 0 then begin
    GetMem(filler, fillerBytes);
    FillChar(filler^, fillerBytes, fillerPattern);
  end;
  New(IoTmpBuf);
  WorldCreate;
  for boardId := 1 to MAX_BOARD do begin
    World.BoardData[boardId] := nil;
    World.BoardLen[boardId] := 0;
  end;
  loaded := WorldLoad('FULLFILE', '.ZZT', false);
  Assign(output, ParamStr(1) + '.OUT');
  Rewrite(output);
  if loaded then
    WriteLn(output, 'pre ', World.BoardCount, ' ', World.Info.CurrentBoard, ' ',
      World.BoardLen[1], ' ', Ord(World.BoardData[1] <> nil))
  else
    WriteLn(output, 'load-failed');
  Close(output);
  if loaded then begin
    BoardOpen(1);
    Assign(output, ParamStr(1) + '.DON');
    Rewrite(output);
    WriteLn(output, 'opened ', World.Info.CurrentBoard, ' ', Board.StatCount, ' ',
      Ord(Board.Tiles[1][1].Element), ' ', Board.Tiles[1][1].Color, ' ',
      Board.Stats[0].X, ' ', Board.Stats[0].Y, ' ', Board.Info.TimeLimitSec);
    Close(output);
  end;
end.
