Unit
  dsPhrase;

Interface

Uses
  ULanguage, dspPhrase, Phrase;

Function dspGetPhrase(Index : integer) : string;

Implementation

Function dspGetPhrase(Index : integer) : string;
Begin
  Case Index of
    hcCursor     : Result:=Ph(phhcCursor    );
    hcWaveform   : Result:=Ph(phhcWaveform  );
    hcSamRate    : Result:=Ph(phhcSamRate   );
    hcNumBits    : Result:=Ph(phhcNumBits   );
    hcGenOptions : Result:=Ph(phhcGenOptions);
    hcCurChart   : Result:=Ph(phhcCurChart  );
    hcSystem     : Result:=Ph(phhcSystem    );
    hcLineMode   : Result:=Ph(phhcLineMode  );
    hcLMLine     : Result:=Ph(phhcLMLine    );
    hcLMStairs   : Result:=Ph(phhcLMStairs  );
    hcLMFreq     : Result:=Ph(phhcLMFreq    );
    hcLMApprox   : Result:=Ph(phhcLMApprox  );
    hcBHOpen     : Result:=Ph(phhcBHOpen    );
    hcBHSave     : Result:=Ph(phhcBHSave    );
    hcBHPlay     : Result:=Ph(phhcBHPlay    );
    hcBHRefresh  : Result:=Ph(phhcBHRefresh );
    hcBHZoom     : Result:=Ph(phhcBHZoom    );
    hcBHLegend   : Result:=Ph(phhcBHLegend  );
    hcBHOptions  : Result:=Ph(phhcBHOptions );
    hcSSBinary   : Result:=Ph(phhcSSBinary  );
    hcSSOctal    : Result:=Ph(phhcSSOctal   );
    hcSSDecimal  : Result:=Ph(phhcSSDecimal );
    hcSSHex      : Result:=Ph(phhcSSHex     );
    hcSSChar     : Result:=Ph(phhcSSChar    );
    hcSnd_not_present : Result:=Ph(phhcSnd_not_present);
    hcSnd_play_error  : Result:=Ph(phhcSnd_play_error );
    hcDemo_Version    : Result:=Ph(phhcDemo_Version   );
    else Result:='';
  End;
End;

End.
