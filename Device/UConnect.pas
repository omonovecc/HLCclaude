unit UConnect;

interface

Uses
  UAllClasses;

Type
  RConnect = record
    Name  : PString;  { Имя линии                                 }
    CType : boolean;  { Тип линии    одинарная=True двойная=False }
    What : Byte;
    Case Byte of
      cnNothing  : ();
      cnHub      : (Hub      : THub      );           { Узел           }
      cnLContact : (LContact : TContact  );           { Левый контакт  }
      cnRContact : (RContact : TContact  );           { Правый контакт }
      cnIContact : (IContact : TIOContact);           { Вход           }
      cnOContact : (OContact : TIOContact);           { Выход          }
  End;

implementation

end.
