FUNCTION-POOL zfgco_plnprice.               "MESSAGE-ID ..

TYPES: tt_return TYPE TABLE OF ztco_plnpricelog,
       tt_details TYPE TABLE OF zco_cds_pln_details,
       tt_a920 TYPE TABLE OF zco_cds_a920_a921_plnpr,
       tt_tcurr TYPE TABLE OF tcurf.

* INCLUDE LZFGCO_PLNPRICED...                " Local class definition
