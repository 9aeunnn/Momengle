import SwiftUI
import RealityKit
import ARKit
import Combine

// MARK: - AR 캡처 ViewModel
final class ARCaptureViewModel: ObservableObject {
    @Published var capturedImage: UIImage?
    
    weak var arView: ARView?
    
    func capture() {
        guard let arView else { return }
        
        arView.snapshot(saveToHDR: false) { image in
            DispatchQueue.main.async {
                self.capturedImage = image
            }
        }
    }
    
    func resetCapture() {
        capturedImage = nil
    }
}

// MARK: - JamoPieceView

struct JamoPieceView: View {
    let piece: JamoPiece
    
    var body: some View {
        Text(piece.text)
            .font(.dunggeunmo(size: 25))
            .frame(width: 54, height: 54)
            .background(Color.primary900)
            .foregroundColor(.black)
            .cornerRadius(12)
            .shadow(radius: 3)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.black.opacity(0.2), lineWidth: 1)
            )
    }
}

// MARK: - SwiftUI에서 ARView 사용하기

struct ARCameraView: UIViewRepresentable {
    @ObservedObject var viewModel: ARCaptureViewModel
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        
        arView.session.run(config)
        viewModel.arView = arView
        
        return arView
    }
    func updateUIView(_ uiView: ARView, context: Context) { }

    static func dismantleUIView(_ uiView: ARView, coordinator: ()) {
        uiView.session.pause()
    }
}

// MARK: - AR Preview View

struct ARPreviewPlaceholderView: View {
    @State private var timerManager = GameTimerManager.shared
    @StateObject private var arViewModel = ARCaptureViewModel()
    @ObservedObject var gameViewModel: GameViewModel
    
    init(gameViewModel: GameViewModel) {
        self.gameViewModel = gameViewModel
    }
    
    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 12),
        count: 5
    )
    
    var body: some View {
        ZStack {
            if let capturedImage = arViewModel.capturedImage {
                Image(uiImage: capturedImage)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            } else {
                ARCameraView(viewModel: arViewModel)
                    .ignoresSafeArea()
            }
            
            Color.white.opacity(0.5)
            GameTopBarView(timerManager: timerManager, rank: gameViewModel.myRank, score: gameViewModel.alphabetCardManager.score)
                .offset(y: -360)
            Spacer()
            VStack {
                Spacer()
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.secondary700.opacity(0.85))
                        .frame(height: 230)
                        .pixelBorder(backgroundColor: .secondary100.opacity(0.85), borderColor: .secondary300, outerBorderColor: .secondary800)
                        .padding()
                    
                    VStack(spacing: 12) {
                        Text(
                            gameViewModel.alphabetCardManager.currentWord.isEmpty
                            ? "단어 조각을 사용해 글자를 만들어보세요"
                            : gameViewModel.alphabetCardManager.currentWord
                        )
                        .font(.dunggeunmo(size: 30))
                        .foregroundStyle(.black)
                    }
                    Spacer()
                }
                .offset(x:0, y: -100)
                
                
                HStack(spacing: 15){
                    Button {
                        gameViewModel.submitWord()
                    } label: {
                        Text("정답제출")
                            .padding(15)
                            .font(.dunggeunmo(size: 17))
                            .foregroundStyle(.black)
                    }
                    .pixelBorder(
                        backgroundColor: .primary700,
                        borderColor: .primary500,
                        outerBorderColor: .primary700,
                        pixel: 3
                    )
                    
                    Button {
                        gameViewModel.removeLastPieceFromBoard()
                    } label: {
                        Text("되돌리기")
                            .padding(15)
                            .font(.dunggeunmo(size: 17))
                            .foregroundStyle(.black)
                    }
                    .pixelBorder(
                        backgroundColor: .red200,
                        borderColor: .red100,
                        outerBorderColor: .red200,
                        pixel: 3
                    )
                }
                
                // MARK: - 카드덱
                AlphabetCardDeck(alphabetCardManager: gameViewModel.alphabetCardManager, isCardClickable: true)
                  .padding(.bottom, 35)

            }
        }
        .ignoresSafeArea()
        .onChange(
            of: gameViewModel.alphabetCardManager.showResultMessage
        ) { _, newValue in
            guard newValue else { return }
            
            ToastManager.shared.show(gameViewModel.alphabetCardManager.resultMessage)
            
            gameViewModel.alphabetCardManager.showResultMessage = false
        }
        .gameEndNavigation(
            timerManager: timerManager,
            gameViewModel: gameViewModel
        )
    }
}

// MARK: - Preview

#Preview {
    let gameViewModel = GameViewModel()
    
    gameViewModel.alphabetCardManager.availablePieces = [
        JamoPiece(text: "ㅎ"),
        JamoPiece(text: "ㅏ"),
        JamoPiece(text: "ㄱ"),
        JamoPiece(text: "ㄱ"),
        JamoPiece(text: "ㅛ")
    ]
    
    return ARPreviewPlaceholderView(
        gameViewModel: gameViewModel
    )
}
