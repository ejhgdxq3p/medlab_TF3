CUDA_VISIBLE_DEVICES=0 nnUNetv2_train 532 3d_fullres 0 &
CUDA_VISIBLE_DEVICES=1 nnUNetv2_train 532 3d_fullres 1 &
CUDA_VISIBLE_DEVICES=2 nnUNetv2_train 532 3d_fullres 2 &
CUDA_VISIBLE_DEVICES=3 nnUNetv2_train 532 3d_fullres 3 &
CUDA_VISIBLE_DEVICES=4 nnUNetv2_train 532 3d_fullres 4 &
wait
