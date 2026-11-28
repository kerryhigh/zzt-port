program RegisterMessageRandomProbe;
uses Game, GameVars, TxtWind;
var
	seed: integer;
begin
	ResourceDataHeader.EntryCount := 0;
	Assign(output, 'REGMSG.OUT');
	Rewrite(output);
	for seed := 0 to 15 do begin
		RandSeed := seed;
		GamePrintRegisterMessage;
		WriteLn(output, 'STATE ', seed, ' ', (RandSeed and $FFFF), ' ', ((RandSeed shr 16) and $FFFF));
	end;
	Close(output);
end.
