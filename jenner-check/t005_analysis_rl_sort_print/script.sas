* Adapted from STAT6250-02_s17-team-1_project2_data_preparation.sas;
* Original loads Rank2015-Edited.xlsx, Rank2016-Edited.xlsx and countries-Edited.xlsx;
* over the wire with proc http + proc import. This bundle substitutes a small inline;
* sample with the same column shape so the merge/retain logic below runs unmodified;

* create output formats (unchanged from the original file);

proc format;
    value Urban_Land_bins
        low-<.1="<10%"
        .1-<.2="10%-20%"
        .2-high=">20%"
    ;
    value Happiness_Score_bins
        low-<3="<3"
        3-<4="3-4"
        4-<5="4-5"
        5-<6="5-6"
        6-<7="6-7"
        7-high=">7"
    ;
    value Population_bins
	low-<10="<10million"
	10-<50="10million - 50million"
        50-<100="50million - 100million"
	100-high=">100million"
    ;
    value Trust_bins
	low-<.1="<10%"
        .1-<.2="10%-20%"
	.2-<.3="20%-30%"
	.3-<.4="30%-40%"
	.4-high=">40%"
    ;
run;

* load the three sample inputs (stand-ins for the wire-fetched xlsx files;
* rows below are a small sample from the World Happiness Report and;
* Ecological Footprint public datasets this repo works with);

data Rank2015_raw;
    infile datalines dlm='|' dsd;
    length Country $64 Region $40;
    input Country Region Happiness_Rank Happiness_Score Economy Family Health Freedom Trust Generosity Dystopia_Residual;
    datalines;
Switzerland|Western Europe|1|7.587|1.39651|1.34951|0.94143|0.66557|0.41978|0.29678|2.51738
Denmark|Western Europe|3|7.527|1.32548|1.36058|0.87464|0.64938|0.48357|0.34139|2.49204
Canada|North America|5|7.427|1.32629|1.32261|0.90563|0.63297|0.32957|0.45811|2.45176
Finland|Western Europe|6|7.406|1.29025|1.31826|0.88911|0.64169|0.41372|0.23351|2.61955
Brazil|Latin America|16|6.983|0.98124|1.23287|0.69702|0.49049|0.17521|0.14574|3.26001
Australia|Australia NZ|10|7.284|1.33358|1.30923|0.93156|0.65124|0.35637|0.43562|2.26646
Japan|Eastern Asia|46|5.987|1.27074|1.25712|0.99111|0.49615|0.1806|0.10705|1.68435
;
run;

data Rank2016_raw;
    infile datalines dlm='|' dsd;
    length Country $64 Region $40;
    input Country Region Happiness_Rank Happiness_Score Economy Family Health Freedom Trust Generosity Dystopia_Residual;
    datalines;
Denmark|Western Europe|1|7.526|1.44178|1.16374|0.79504|0.57941|0.44453|0.36171|2.73939
Switzerland|Western Europe|2|7.509|1.52733|1.14524|0.86303|0.58557|0.41203|0.28083|2.69463
Finland|Western Europe|5|7.413|1.40598|1.13464|0.81091|0.57104|0.41004|0.25492|2.82596
Canada|North America|6|7.404|1.44015|1.0961|0.8276|0.5737|0.31329|0.44834|2.70485
Australia|Australia NZ|9|7.313|1.44443|1.10476|0.8512|0.56837|0.32331|0.47407|2.5465
Brazil|Latin America|17|6.952|1.08754|1.03938|0.61415|0.40425|0.14166|0.15776|3.50733
Japan|Eastern Asia|53|5.921|1.38007|1.06054|0.91491|0.46761|0.18985|0.10224|1.80584
;
run;

data countries_raw;
    infile datalines dlm='|' dsd;
    length Country $64 Region $40;
    input Country Region Population HDI GDP_per_Capita Cropland_Footprint Grazing_Footprint
          Forest_Footprint Carbon_Footprint Fish_Footprint Total_Ecological_Footprint
          Cropland Grazing_Land Forest_Land Fishing_water Urban_Land Total_Biocapacity
          Biocapacity_Deficit_or_Reserve Earths_Required Countries_Required Data_Quality;
    datalines;
Switzerland|Northern Eastern Europe|8|0.93|88506.20|0.75|0.22|0.38|4.26|0.07|5.79|0.32|0.12|0.74|0.01|0.12|1.3|-4.48|3.34|4.44|6
Denmark|European Union|5.6|0.92|61413.60|1.18|0.47|0.77|2.6|0.24|5.51|2.38|0.01|0.34|1.8|0.25|4.78|-0.73|3.18|1.15|5
Canada|North America|34.84|0.91|52145.40|1.46|0.33|1.2|5|0.12|8.17|3.11|0.29|9.12|3.41|0.07|16.01|7.83|4.72|0.51|5
Finland|European Union|5.41|0.88|50960.20|0.5|0.3|1.1|3.6|0.15|5.87|2.9|0.4|7.5|0.6|0.06|13.44|7.57|3.39|0.44|3
Brazil|Latin America|198.66|0.75|13237.60|0.62|0.85|0.6|0.91|0.04|3.11|1|1|6.82|0.17|0.09|9.08|5.97|1.8|0.34|5
Australia|Asia Pacific|23.05|0.93|66604.20|2.68|0.63|0.89|4.85|0.11|9.31|5.42|5.81|2.01|3.19|0.14|16.57|7.26|5.37|0.56|5
Japan|Asia Pacific|127.25|0.89|46201.60|0.53|0.1|0.27|3.69|0.33|5.02|0.16|0|0.35|0.1|0.1|0.72|-4.3|2.9|7.01|6
;
run;

* sort and check raw datasets for duplicates with respect to their unique ids;
proc sort
        nodupkey
        data=Rank2015_raw
        dupout=Rank2015_raw_dups
        out=Rank2015_raw_sorted
    ;
    by
        Country
    ;
run;
proc sort
        nodupkey
        data=Rank2016_raw
        dupout=Rank2016_raw_dups
        out=Rank2016_raw_sorted
    ;
    by
        Country
    ;
run;
proc sort
        nodupkey
        data=countries_raw
        dupout=countries_raw_dups
        out=countries_raw_sorted
    ;
    by
        Country
    ;
run;

* combine 2015 and 2016 data vertically, and compute year-over-year change in;
* Happiness Rank, retaining all C2015-2016 fields and y-o-y Happiness Rank change;
data Rank2016_raw_with_yoy_change;
    length
	    Country $64;
    set
        Rank2015_raw_sorted(in=C2015_data_row)
        Rank2016_raw_sorted(in=C2016_data_row)
    ;
    retain
        Happiness_Rank_2015
	Happiness_Score_2015
    ;
    by
        Country
    ;
    if
        C2016_data_row=1
    then
        do;
            Rank_change_2015_to_2016 =
                Happiness_Rank
                -
                Happiness_Rank_2015
            ;
	    Score_change_2015_to_2016 =
	        Happiness_Score
		-
		Happiness_Score_2015
	    ;
            output;
        end;
	else if
        C2015_data_row=1
    then
        do;
            Happiness_Rank_2015 = Happiness_Rank;
	    Happiness_Score_2015 = Happiness_Score;
        end;
run;

* build analytic dataset from raw datasets with the least number of columns and;
* minimal cleaning/transformation needed to address research questions;
data country_analytic_file;
    length
    Country $64
    ;
    retain
        Country
        Region
	Population
	Happiness_Rank
	Happiness_Rank_2015
	Rank_change_2015_to_2016
        Happiness_Score
	Happiness_Score_2015
	Score_change_2015_to_2016
	Economy
        Family
        Health
        Freedom
        Trust
        Generosity
        Dystopia_Residual
	HDI
	GDP_per_Capita
	Cropland_Footprint
	Grazing_Footprint
	Forest_Footprint
	Carbon_Footprint
	Fish_Footprint
	Total_Ecological_Footprint
	Cropland
	Grazing_Land
	Forest_Land
	Fishing_water
	Urban_Land
	Total_Biocapacity
	Biocapacity_Deficit_or_Reserve
	Earths_Required
	Countries_Required
	Data_Quality
    ;
    keep
        Country
        Region
	Population
	Happiness_Rank
	Happiness_Rank_2015
	Rank_change_2015_to_2016
        Happiness_Score
	Happiness_Score_2015
	Score_change_2015_to_2016
	Economy
        Family
        Health
        Freedom
        Trust
        Generosity
        Dystopia_Residual
	HDI
	GDP_per_Capita
	Cropland_Footprint
	Grazing_Footprint
	Forest_Footprint
	Carbon_Footprint
	Fish_Footprint
	Total_Ecological_Footprint
	Cropland
	Grazing_Land
	Forest_Land
	Fishing_water
	Urban_Land
	Total_Biocapacity
	Biocapacity_Deficit_or_Reserve
	Earths_Required
	Countries_Required
	Data_Quality
    ;
    merge
        Rank2016_raw_with_yoy_change
        countries_raw_sorted
    ;
    by
        Country
    ;
run;


* Adapted from STAT6250-02_s17-team-1_project2_data_analysis_by_RL.sas;
* Research Question: What are top five countries whose ranking increased most from 2015 to 2016;

proc sort
    data=country_analytic_file
    out=country_analytic_file_sorted_RL
    ;
    by descending Rank_change_2015_to_2016
    ;
run;

proc print
        data=country_analytic_file_sorted_RL(obs=5)
    ;
    id
        Country
    ;
    var
        Rank_change_2015_to_2016
    ;
run;
