finsphere_backend/
├── app/                       
│   ├── api/                   
│   │   ├── routes/            
│   │   │   ├── recommendations.py 
│   │   │   └── chatbot.py     
│   │   └── router.py          
│   ├── core/                  
│   │   ├── config.py          
│   │   └── exceptions.py      
│   ├── models/                
│   │   └── schemas.py         # Pydantic validation models
│   ├── services/              
│   │   ├── ml_service.py      # Loads the .pkl model and runs predictions
│   │   └── nlp_service.py     # Handles text processing and predefined responses
│   ├── utils/                 
│   └── main.py                
├── ml_pipeline/               # Offline training environment
│   ├── data/                  # Synthetic CSV datasets
│   ├── train_model.py         # Script to train Scikit-learn Decision Tree
│   └── saved_models/          # Exported decision_tree.pkl
├── tests/                     
├── requirements.txt           
└── Dockerfile