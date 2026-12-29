<?php
error_reporting(E_ALL);
ini_set('display_errors', TRUE);
ini_set('display_startup_errors', TRUE);
$db_host      = "localhost";
$db_user      = "dummy";
$db_pass      = "";
$db_name      = "orthoquery";
$db_cxn       = mysqli_connect($db_host,$db_user,$db_pass,$db_name);
mysqli_set_charset($db_cxn, "utf8");
$species_list = $_POST["species_list"];
$species_list = mysqli_real_escape_string($db_cxn,$species_list);
$orthogroup   = $_POST["orthogroup"];
$orthogroup   = mysqli_real_escape_string($db_cxn,$orthogroup);
$species_arr  = explode(",",$species_list);
$num_species  = count($species_arr);
$inner_q_str  = "";
foreach($species_arr as $species){
    $inner_q_str .= "\"$species\"," ;
    }
$inner_q_str = rtrim($inner_q_str, ",");
$gene_q      = "SELECT DISTINCT `accession`,`location`,`domains`,`species`,`sequence` FROM `orthoquery` WHERE `species` IN ($inner_q_str) AND `orthogroup` = \"$orthogroup\" ORDER BY `species` ASC ;";
$gene_res    = mysqli_query($db_cxn,$gene_q);
$gene_num    = mysqli_num_rows($gene_res);
if( $gene_num >=1 ){
	$inner_xml_str =	"  <query_str>0</query_str>\n".
	                	"  <num_species>$num_species</num_species>\n".
						"  <orthogroup>$orthogroup</orthogroup>\n";
	$gene_arr = mysqli_fetch_all($gene_res, MYSQLI_ASSOC);
	foreach($species_arr as $species){
		$gene_count = 0 ;
		$gene_inner_xml = "";
		foreach ($gene_arr as $gene) {
			$gene_species = $gene["species"];
			$accession    = $gene["accession"];
			$location     = $gene["location"];
			$domains      = $gene["domains"];
			$sequence     = $gene["sequence"];
			if($gene_species == $species){
				$gene_count++ ;
				$gene_inner_xml .=	"    <gene>\n".
									"      <accession>$accession</accession>\n".
									"      <location>$location</location>\n".
									"      <domains>$domains</domains>\n".
									"      <sequence>$sequence</sequence>\n".
									"    </gene>\n";
				}
			}
		$inner_xml_str .=	"  <entry>\n".
							"    <species>$species</species>\n".
							"    <gene_count>$gene_count</gene_count>\n".
							"$gene_inner_xml".
							"  </entry>\n";
		}
	}
else{
	$inner_xml_str =	"  <query_str>1</query_str>\n".
						"  <orthogroup>$orthogroup</orthogroup>\n";
	}
$xml_str = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n".
           "<og_info>\n".
           "$inner_xml_str".
           "</og_info>\n";
print $xml_str;
?>