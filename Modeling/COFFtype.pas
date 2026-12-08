unit COFFtype;

interface

Type
  TFileHeader=record
    f_magic     : word;            // magic number $DCCE
    f_nscns     : word;            // number of sections
    f_timdat    : longint;         // time & date stamp
    f_symptr    : longint;         // file pointer to symtab
    f_nsyms     : longint;         // number of symtab entries
    f_opthdr    : word;            // sizeof(optional hdr)
    f_flags     : word;            // flags
  end;

implementation

end.
 