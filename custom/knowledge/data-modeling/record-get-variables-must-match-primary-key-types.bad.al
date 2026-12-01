table 50100 "Sample Vendor Item"
{
    fields
    {
        field(1; "Import No."; Code[20]) { }
        field(2; "Vendor Item No."; Text[50]) { }
    }
    keys
    {
        key(PK; "Import No.", "Vendor Item No.") { Clustered = true; }
    }
}

codeunit 50100 "Sample Vendor Item Lookup"
{
    procedure TryFindVendorItem(ImportNo: Code[20]; RawParentItemNo: Text): Boolean
    var
        VendorItem: Record "Sample Vendor Item";
        // Anti-pattern: Code[20] uppercases the value and truncates at 20 chars,
        // even though the second primary key field is Text[50].
        ParentItemNo: Code[20];
    begin
        ParentItemNo := CopyStr(RawParentItemNo, 1, MaxStrLen(ParentItemNo));
        if ParentItemNo = '' then
            exit(false);

        // Compiles without warning, but silently returns false for mixed-case
        // or longer "Vendor Item No." values.
        exit(VendorItem.Get(ImportNo, ParentItemNo));
    end;
}
