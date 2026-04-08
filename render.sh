BLEND_FILE="final_scene.blend"
TOTAL_FRAMES=240
NUM_GPUS=8
FRAMES_PER_GPU=$((TOTAL_FRAMES / NUM_GPUS))

for GPU_ID in $(seq 0 $((NUM_GPUS - 1))); do
    START_FRAME=$((GPU_ID * FRAMES_PER_GPU + 1))

    if [ $GPU_ID -eq $((NUM_GPUS - 1)) ]; then
        END_FRAME=$((TOTAL_FRAMES))
    else
        END_FRAME=$(((GPU_ID + 1) * FRAMES_PER_GPU))
    fi

    echo "GPU ${GPU_ID}: frame ${START_FRAME} -> ${END_FRAME}"

    CUDA_VISIBLE_DEVICES=${GPU_ID} nohup ../../blender/blender -b ${BLEND_FILE} \
        -E CYCLES \
        -o renders/ \
        -s ${START_FRAME} \
        -e ${END_FRAME} \
        -a \
        -- \
        --cycles-device OPTIX \
        > gpu_${GPU_ID}.log 2>&1 &

done
