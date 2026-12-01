program SOUNDTIK;
uses Sounds;
var
	output: text;
	i: integer;
    input: string;
procedure StartPattern(pattern: string);
begin
	SoundEnabled := true;
	SoundBlockQueueing := false;
	SoundCurrentPriority := 1;
	SoundDurationMultiplier := 1;
	SoundDurationCounter := 1;
	SoundBuffer := pattern;
	SoundBufferPos := 1;
	SoundIsPlaying := true;
	SoundTimeCheckCounter := 0;
	TimerTicks := 0;
end;
begin
	Assign(output, 'SOUNDTIK.OUT');
	Rewrite(output);
	StartPattern(#0);
	Flush(output);
	SoundProbeTick;
	WriteLn(output, 'single ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);

	StartPattern(#0#1#64);
	SoundProbeTick;
	WriteLn(output, 'odd-first ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);
	SoundProbeTick;
	WriteLn(output, 'odd-end ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);

	StartPattern(#0#1);
	SoundProbeTick;
	WriteLn(output, 'even-first ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);
	SoundProbeTick;
	WriteLn(output, 'even-end ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);

	{ A zero duration underflows the byte counter on the next timer tick. }
	StartPattern(#0#0#64#1);
	SoundProbeTick;
	WriteLn(output, 'zero-first ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);
	for i := 1 to 255 do SoundProbeTick;
	WriteLn(output, 'zero-wrapped ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);
	SoundProbeTick;
	WriteLn(output, 'zero-next ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);

	{ Exercise the real parser, queue, and timer on its maximum 255-byte result. }
	input := '';
	for i := 1 to 128 do input := input + 'C';
	StartPattern('');
	SoundQueue(1, SoundParse(input));
	for i := 1 to 127 do SoundProbeTick;
	WriteLn(output, 'parse-255-before-tail ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);
	SoundProbeTick;
	WriteLn(output, 'parse-255-lone-tail ', TimerTicks, ' ', SoundBufferPos, ' ',
		SoundDurationCounter, ' ', Ord(SoundIsPlaying), ' ',
		Length(SoundBuffer), ' ', Ord(SoundBuffer[Length(SoundBuffer)]));
	Flush(output);
	Close(output);
end.
