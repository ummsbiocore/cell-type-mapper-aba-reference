$HOSTNAME = ""
params.outdir = 'results'  


if (!params.h5_input){params.h5_input = ""} 
if (!params.unlabeled_input){params.unlabeled_input = ""} 
if (!params.marker_json){params.marker_json = ""} 

g_2_1_g_8 = file(params.h5_input, type: 'any')
if (params.unlabeled_input){
   Channel.fromPath(params.unlabeled_input, type: 'any').map{ file -> tuple(file.baseName, file) }.set{g_9_0_g_12}
} else {
	g_9_0_g_12 = Channel.empty()
}
g_11_0_g_8 = file(params.marker_json, type: 'any')

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 8
    $MEMORY = 32 
}
//* platform
//* platform
//* autofill

process prepare_h5ad {

input:
 tuple val(name), file(input_rds)

output:
 path "${name}.h5ad"  ,emit:g_12_h5ad02_g_8 

container "quay.io/viascientific/cell_type_mapper_helper:1.0.1"

script:

"""
ls
prepare_h5ad.R ${input_rds}
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 8
    $MEMORY = 32 
}
//* platform
//* platform
//* autofill

process map_unlabeled_data {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /mapping_output.*$/) "output/$filename"}
input:
 path query_markers
 path precomputed_stats
 path unlabeled_input

output:
 path "mapping_output*"  ,emit:g_8_csvout00 

container 'quay.io/viascientific/cell-type-mapper:1.0.0'

script:

type_assignment_normalization = params.map_unlabeled_data.type_assignment_normalization
type_assignment_bootstrap_factor = params.map_unlabeled_data.type_assignment_bootstrap_factor
type_assignment_bootstrap_iteration = params.map_unlabeled_data.type_assignment_bootstrap_iteration
type_assignment_rng_seed = params.map_unlabeled_data.type_assignment_rng_seed


//* @style @multicolumn:{type_assignment_normalization, type_assignment_bootstrap_factor, type_assignment_bootstrap_iteration, type_assignment_rng_seed}
	
"""
python -m cell_type_mapper.cli.from_specified_markers \
--query_path ${unlabeled_input} \
--extended_result_path mapping_output.json \
--csv_result_path mapping_output.csv \
--drop_level CCN20230722_SUPT \
--cloud_safe False \
--query_markers.serialized_lookup ${query_markers} \
--precomputed_stats.path ${precomputed_stats} \
--type_assignment.normalization ${type_assignment_normalization} \
--type_assignment.n_processors $task.cpus \
--type_assignment.bootstrap_factor ${type_assignment_bootstrap_factor} \
--type_assignment.bootstrap_iteration ${type_assignment_bootstrap_iteration} \
--type_assignment.rng_seed ${type_assignment_rng_seed}
"""

}


workflow {


prepare_h5ad(g_9_0_g_12)
g_12_h5ad02_g_8 = prepare_h5ad.out.g_12_h5ad02_g_8


map_unlabeled_data(g_11_0_g_8,g_2_1_g_8,g_12_h5ad02_g_8)
g_8_csvout00 = map_unlabeled_data.out.g_8_csvout00


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
