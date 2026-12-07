// One attribute value of one item, as the API page items({id})/attributes shows it. Temporary: the rows are read
// from and written to Item Attribute / Item Attribute Value / Item Attribute Value Mapping by "PG Item Attribute Mgt".
table 50100 "PG Item Attribute Buffer"
{
    Caption = 'powerGate Item Attribute';
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item Id"; Guid) { Caption = 'Item Id'; }
        field(2; Name; Text[250]) { Caption = 'Name'; }
        field(3; "Item No."; Code[20]) { Caption = 'Item No.'; }
        field(4; Value; Text[250]) { Caption = 'Value'; }
        field(5; "Attribute Type"; Option)
        {
            Caption = 'Attribute Type';
            OptionMembers = Option,Text,"Integer","Decimal",Date;
        }
        field(6; "Unit of Measure"; Text[30]) { Caption = 'Unit of Measure'; }
    }

    keys
    {
        key(PK; "Item Id", Name) { Clustered = true; }
    }
}
