
import numpy as np
from .mfcc_fn import mfccfn
from sklearn.model_selection import train_test_split

import tensorflow as tf
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Conv1D, MaxPooling1D, Flatten, Dense, Dropout
from tensorflow.keras.utils import to_categorical

import os

def predict_wav(path):
    X = []
    fn=os.path.join(path)
    fe=mfccfn(fn)
    print(fn)
    X.append(fe)



    X=np.array(X)

    model = tf.keras.models.load_model(r"C:\Users\HP\PycharmProjects\vehicleds\myapp\cnn_model.keras")
    res=model.predict(X)[0]
    print(res)
    arr = np.array(res)

    max_index = np.argmax(arr)
    fn=os.listdir(r"C:\Users\HP\PycharmProjects\vehicleds\dataset\training")
    return fn[max_index]
