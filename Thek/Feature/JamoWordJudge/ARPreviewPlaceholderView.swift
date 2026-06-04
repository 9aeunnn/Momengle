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
}

// MARK: - AR Preview View

struct ARPreviewPlaceholderView: View {
    let word: String

    @StateObject private var arViewModel = ARCaptureViewModel()
    @StateObject private var viewModel = GameViewModel()
    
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

            VStack {
                Spacer()
                
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.secondary900.opacity(0.85))
                        .stroke(.black, lineWidth: 1)
                        .frame(height: 230)
                        .padding()
                    
                    VStack(spacing: 12) {
                        Text(
                            viewModel.gameState.currentWord.isEmpty
                            ? "단어 조각을 사용해 글자를 만들어보세요"
                            : viewModel.gameState.currentWord
                        )
                        .font(.dunggeunmo(size: 30))
                        .foregroundStyle(.black)
                    }
                    Spacer()
                }
                .offset(x:0, y: -100)
                
                
                HStack{
                    Button {
                        viewModel.submitWord()
                    } label: {
                        Text("정답제출")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.yellow03)
                        .font(.dunggeunmo(size: 15))
                            .foregroundStyle(.black)
                            .frame(width: 98, height: 32)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    
                    Button {
                        viewModel.removeLastPieceFromBoard()
                    } label: {
                        Text("되돌리기")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.yellow03)
                        .font(.dunggeunmo(size: 15))
                            .foregroundStyle(.black)
                            .frame(width: 98, height: 32)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                }
                
// MARK: - 카드덱
                VStack(alignment: .leading) {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(viewModel.availablePieces) { piece in
                                Button {
                                    viewModel.addPieceToBoard(piece)
                                } label: {
                                    JamoPieceView(piece: piece)
                                }
                            }
                        }
                        .padding()
                    }
                    .frame(height: 230)
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(.yellow01.opacity(0.85))
                            .stroke(.black, lineWidth: 1)
                    )
                    .padding()
                    .offset(x: 0, y: 10)
                }
            }
            if viewModel.gameState.showResultMessage {
                Text(viewModel.gameState.resultMessage)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.vertical, 50)
                    //문구 2초만 보이도록
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            viewModel.gameState.showResultMessage = false
                        }
                    }
            }
        }
    }
}

// MARK: - Preview

struct ARPreviewPlaceholderView_Previews: PreviewProvider {
    static var previews: some View {
        ARPreviewPlaceholderView(word: "")
    }
}
