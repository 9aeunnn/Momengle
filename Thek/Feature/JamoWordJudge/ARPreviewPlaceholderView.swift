import SwiftUI


// MARK: - AR Preview View

struct ARPreviewPlaceholderView: View {
    @State private var timerManager = GameTimerManager.shared
    @ObservedObject var gameViewModel: GameViewModel
    let role: PlayerRole
    
    init(
        gameViewModel: GameViewModel,
        role: PlayerRole
    ) {
        self.gameViewModel = gameViewModel
        self.role = role
    }
    
    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 12),
        count: 5
    )
    
    var body: some View {
        ZStack {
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
            gameViewModel: gameViewModel,
            role: role
        )
        .onDisappear {
            if !timerManager.isTimesUp {
                gameViewModel.returnBoardPiecesToDeck()
            }
        }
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
        gameViewModel: gameViewModel,
        role: .host
    )
}
