import pandas as pd

from scipy.io import savemat 

### data loader / binning and prepro
def load_dataset(dataset_path):
    for i, p in enumerate(dataset_path.iterdir()):
        datafile = list(p.glob("*.parquet"))
        assert len(datafile) == 1
        
        df_ = pd.read_parquet(datafile)
        if i == 0:
            df = df_
        else:
            df = pd.concat([df, df_])

    return df

def save_dataset_to_mat(dataset, save_path):
    # resave dataset as a mat file for testing the pipeline alongside tim's matlab code

    df = dataset
    fname = "dataset"

    mat_dict = {col: df[col].to_numpy() for col in df.columns}
    savemat(save_path / f"{fname}.mat", {"data": mat_dict})