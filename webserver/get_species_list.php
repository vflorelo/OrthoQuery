<?php
#error_reporting(E_ALL);
#ini_set('display_errors', TRUE);
#ini_set('display_startup_errors', TRUE);
$db_host       = "localhost";
$db_user       = "dummy";
$db_pass       = "";
$db_name       = "orthoquery";
$db_cxn        = mysqli_connect($db_host,$db_user,$db_pass,$db_name);
mysqli_set_charset($db_cxn, "utf8");
$species_q     = "SELECT DISTINCT `species`,`gene_count` FROM `species` ORDER BY `species` ASC;";
$species_res   = mysqli_query($db_cxn,$species_q);
$species_num   = mysqli_num_rows($species_res);
if( $species_num >=1){
    $inner_xml_str = "  <query_str>0</query_str>\n" ;
    foreach($species_res as $species_hit){
        $species        = $species_hit["species"];
        $gene_count     = $species_hit["gene_count"];
        $inner_xml_str .=   "  <entry>\n".
                            "    <species>$species</species>\n".
                            "    <gene_count>$gene_count</gene_count>\n".
                            "  </entry>\n";
    }
}
else{
    $inner_xml_str .= "  <query_str>1</query_str>\n";
}
$xml_str =  "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n".
            "<species_list>\n".
            "$inner_xml_str".
            "</species_list>\n";
print $xml_str;
?>
