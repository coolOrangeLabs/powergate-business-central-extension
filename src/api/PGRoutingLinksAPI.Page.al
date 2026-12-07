// api/coolorange/powergate/v1.0/companies({id})/routingLinks: a read-only lookup API v2.0 does not have.
page 50106 "PG RoutingLinks API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'routingLink';
    EntitySetName = 'routingLinks';
    SourceTable = "Routing Link";
    ODataKeyFields = SystemId;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(code; Rec.Code) { Caption = 'Code'; }
                field(description; Rec.Description) { Caption = 'Description'; }
            }
        }
    }
}
