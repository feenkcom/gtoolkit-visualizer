Class {
	#name : #GtSequenceDiagramActorElement,
	#superclass : #BrVerticalPane,
	#traits : 'TGtWithSequenceDiagramParticipantViewModel',
	#classTraits : 'TGtWithSequenceDiagramParticipantViewModel classTrait',
	#instVars : [
		'labelElement',
		'actorElement'
	],
	#category : #'GToolkit-SequenceDiagram-UI'
}

{ #category : #testing }
GtSequenceDiagramActorElement >> hasInspecteableModel [
	^ self hasParticipantViewModel and: [ self participantViewModel hasModel ]
]

{ #category : #initialization }
GtSequenceDiagramActorElement >> initialize [
	super initialize.
	self initializeChildren.
	self initializeStyle.
	self initializeEventHandlers.
	self initializeAsyncElementFuture.

	self fitContent.
	self constraintsDo: [ :c | c grid vertical alignBottom ]
]

{ #category : #initialization }
GtSequenceDiagramActorElement >> initializeAsyncElementFuture [
	self
		withAsyncFutureDo: [ :anAsyncElementFuture | 
			anAsyncElementFuture
				whenPending: [ :anElement |  ];
				whenError: [ :theContainer :anError |  ];
				whenSuccess: [ :anElement :aParticipant | 
					self updateElementWithParticipant: aParticipant ] ]
]

{ #category : #initialization }
GtSequenceDiagramActorElement >> initializeChildren [
	self updateIcon: nil.
	self updateLabel: 'Actor'
]

{ #category : #initialization }
GtSequenceDiagramActorElement >> initializeEventHandlers [
	self when: BlClickEvent do: [ :anEvent | self onMouseClick: anEvent ]
]

{ #category : #initialization }
GtSequenceDiagramActorElement >> initializeStyle [
	self
		aptitude: (BrStyleCommonAptitude new
				hovered: [ :aStyle | aStyle do: [ self styleHovered ] after: [ self styleDefault ] ]).
	self styleDefault
]

{ #category : #'private - instance creation' }
GtSequenceDiagramActorElement >> newActorButton [
	^ BrButton new
		action: [ :aButton :aModel :anEvent | self onMouseClick: anEvent ];
		yourself
]

{ #category : #'private - instance creation' }
GtSequenceDiagramActorElement >> newFadedButtonWith: aContentAptitude [
	^ self newActorButton
		aptitude: BrGlamorousFadedButtonExteriourAptitude new
				+ BrGlamorousButtonRectangularAptitude new + aContentAptitude;
		yourself
]

{ #category : #'private - instance creation' }
GtSequenceDiagramActorElement >> newIconButton: anIconStencil [
	^ (self newFadedButtonWith: BrGlamorousButtonIconAptitude new)
		beSmallSize;
		icon: anIconStencil;
		yourself
]

{ #category : #'private - instance creation' }
GtSequenceDiagramActorElement >> newTextButton: aName [
	^ self newActorButton
		aptitude: BrGlamorousFadedButtonWithLabelAptitude;
		label: aName;
		yourself
]

{ #category : #'private - event handling' }
GtSequenceDiagramActorElement >> onMouseClick: anEvent [
	self hasInspecteableModel ifFalse: [ ^ self ].

	self phlow spawnObject: self participantViewModel model
]

{ #category : #'private - announcement handling' }
GtSequenceDiagramActorElement >> onParticipantChanged: anAnnouncement [
	self requestElementUpdate
]

{ #category : #'api - participant view model' }
GtSequenceDiagramActorElement >> onParticipantViewModelChanged [
	self requestElementUpdate
]

{ #category : #'private - updating' }
GtSequenceDiagramActorElement >> requestElementUpdate [
	self
		withAsyncFutureDo: [ :anAsyncElementFuture | anAsyncElementFuture future: [ self participantViewModel participant ] ]
]

{ #category : #initialization }
GtSequenceDiagramActorElement >> styleDefault [
	| aForeground |
	aForeground := self theme label defaultTextForeground.
	labelElement ifNotNil: [ :aLabel | aLabel aptitude foreground: aForeground ].
	self styleIconWithBorderColor: aForeground
]

{ #category : #'private - styling' }
GtSequenceDiagramActorElement >> styleHovered [
	self hasInspecteableModel ifFalse: [ ^ self ].
	labelElement
		ifNotNil: [ :aLabel | aLabel aptitude foreground: self theme button hoveredTextColor ].
	self styleIconWithBorderColor: self theme button hoveredBorderColor
]

{ #category : #styling }
GtSequenceDiagramActorElement >> styleIconWithBorderColor: aColor [
	(actorElement isKindOf: BlScalableElement) ifFalse: [ ^ self ].
	actorElement contentElement
		background: self theme default contentBackground;
		border: (BlBorder paint: aColor width: 1)
]

{ #category : #'api - participant view model' }
GtSequenceDiagramActorElement >> subscribeToParticipantViewModel [
	self participantViewModel weak
		when: GtSequenceDiagramParticipantChanged
		send: #onParticipantChanged:
		to: self
]

{ #category : #'api - participant view model' }
GtSequenceDiagramActorElement >> unsubscribeFromParticipantViewModel [
	self participantViewModel unsubscribe: self
]

{ #category : #'private - updating' }
GtSequenceDiagramActorElement >> updateActorElement: anElement [
	anElement constraintsDo: [ :c | c linear horizontal alignCenter ].
	actorElement
		ifNil: [ self addChild: anElement at: 1 ]
		ifNotNil: [ self replaceChild: actorElement with: anElement ].
	actorElement := anElement
]

{ #category : #'private - updating' }
GtSequenceDiagramActorElement >> updateElementWithParticipant: aParticipant [
	aParticipant isTextOnly
		ifTrue: [ self updateActorElement: (self newTextButton: aParticipant name).
			self updateLabel: nil ]
		ifFalse: [ self updateIcon: aParticipant icon.
			self updateLabel: aParticipant name ].
	((self states hasState: BlElementState hovered)
		and: [ self hasInspecteableModel ])
		ifTrue: [ self styleHovered ]
		ifFalse: [ self styleDefault ]
]

{ #category : #'private - updating' }
GtSequenceDiagramActorElement >> updateIcon: anIconStencil [
	self
		updateActorElement: (anIconStencil
				ifNil: [ BrGlamorousVectorIcons actor asElement asScalableElement
						height: 42;
						yourself ]
				ifNotNil: [ self newIconButton: anIconStencil ])
]

{ #category : #'private - updating' }
GtSequenceDiagramActorElement >> updateLabel: aName [
	| aText |
	aText := aName ifNil: [ '' ] ifNotNil: #asRopedText.
	aText
		ifEmpty: [ labelElement
				ifNotNil: [ self removeChild: labelElement.
					labelElement := nil ].
			^ self ].
	labelElement
		ifNil: [ labelElement := BrLabel new
					fitContent;
					aptitude: BrGlamorousLabelAptitude new;
					constraintsDo: [ :c | c linear horizontal alignCenter ].
			self addChild: labelElement ].
	labelElement text: aText
]
