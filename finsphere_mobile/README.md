finsphere_mobile/
├── android/                   
├── ios/                       
├── assets/                    
│   ├── images/                
│   └── icons/                 
├── lib/                       
│   ├── core/                  # App-wide shared resources
│   │   ├── constants/         
│   │   ├── theme/             
│   │   ├── network/           
│   │   ├── utils/             
│   │   └── widgets/           # Global reusable UI (buttons, generic inputs)
│   ├── features/              # Feature-based modular code
│   │   ├── auth/              
│   │   ├── dashboard/         
│   │   ├── locator/           
│   │   ├── comparison/        
│   │   ├── recommendations/   
│   │   ├── chatbot/           
│   │   └── education/         
│   │       ├── screens/       # UI Pages for the specific feature
│   │       ├── widgets/       # Highly specific UI components
│   │       └── services/      # API/Firebase logic for the specific feature
│   ├── models/                # Global data models
│   ├── state/                 # Global state providers
│   └── main.dart              
└── pubspec.yaml

<!-- map key ::: AIzaSyB6RXOfTmwh_60Dni4fQmb_oeihS-OOizc -->