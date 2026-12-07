// The picture of one item, as the API page items({id})/picture shows it: GET .../pictureContent reads the bytes,
// PATCH .../pictureContent (If-Match: *) replaces the picture. Temporary; "PG Item Picture Mgt" moves the bytes
// between this Blob and the item's Picture media set.
table 50102 "PG Item Picture Buffer"
{
    Caption = 'powerGate Item Picture';
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item Id"; Guid) { Caption = 'Item Id'; }
        field(2; "Item No."; Code[20]) { Caption = 'Item No.'; }
        field(3; Content; Blob) { Caption = 'Content'; }
        field(4; "Mime Type"; Text[100]) { Caption = 'Mime Type'; }
        field(5; Width; Integer) { Caption = 'Width'; }
        field(6; Height; Integer) { Caption = 'Height'; }
    }

    keys
    {
        key(PK; "Item Id") { Clustered = true; }
    }
}
