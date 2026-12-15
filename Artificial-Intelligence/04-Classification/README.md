# Classification on four datasets

[University Projects](../../README.md) · Artificial Intelligence · CA4

[Classification notebook](classification.ipynb) · [Data files](Data)

| Dataset | Prediction | Experiment |
| --- | --- | --- |
| [DaneshChat](Data/daneshchat_logs.csv) | Message loss and spam | Build a decision tree and compare classifiers including Gaussian naive Bayes and a random forest. |
| [Student burnout](Data/student_burnout.csv) | Burnout level | Compare a custom softmax classifier with logistic regression in scikit-learn. |
| [Trekking](Data/trekking_expedition.csv) | Route safety | Add a combined environmental danger feature and compare two decision trees. |
| [Music taste](Data/student_music_taste.csv) | Preferred genre | Encode categories, scale features and vary the number of nearest neighbors. |

## Saved validation results

On the burnout dataset, the custom classifier reached 82% accuracy and a macro F1 score of 0.7462. Logistic regression reached 81% and 0.7254. On the music dataset, five neighbors gave 76.43% accuracy. The graph shows how training and validation accuracy changed as the neighborhood grew.

![Training and validation accuracy by number of neighbors](neighbor-count.png)

Open the notebook from this folder with NumPy, pandas, Matplotlib and scikit-learn. The four CSV paths use the capitalized folder name `Data`.
